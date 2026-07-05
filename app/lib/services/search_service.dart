import '../models/kural.dart';
import '../data/topic_synonyms.dart';
import 'kural_repository.dart';

/// Fully-offline search. Turns a word or a natural-language question into a
/// ranked list of relevant Kurals using two signals:
///
///   1. TOPIC match  — the query concept is mapped (via a synonym table and the
///      chapter names themselves) to one or more of the 133 adhikarams.
///   2. KEYWORD match — query words are scored against each Kural's English
///      translation, couplet and explanation (and Tamil fields for Tamil input).
///
/// No network, no API key. Everything runs on the bundled dataset.
class SearchService {
  final KuralRepository repo;
  SearchService(this.repo);

  // Words that carry no topical meaning in a query/question.
  static const Set<String> _stop = {
    'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'to', 'of', 'in', 'on',
    'for', 'and', 'or', 'what', 'whats', 'how', 'why', 'who', 'when', 'where',
    'which', 'do', 'does', 'did', 'can', 'should', 'would', 'about', 'tell',
    'me', 'give', 'show', 'explain', 'define', 'meaning', 'definition', 'say',
    'says', 'said', 'kural', 'thirukkural', 'valluvar', 'good', 'bad', 'i',
    'my', 'we', 'you', 'your', 'it', 'this', 'that', 'some', 'any', 'with',
    'from', 'get', 'find', 'need', 'want', 'please', 'know', 'more',
  };

  bool _hasTamil(String s) =>
      s.runes.any((r) => r >= 0x0B80 && r <= 0x0BFF);

  List<String> _tokenize(String query) {
    final cleaned = query
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9஀-௿\s-]"), ' ')
        .trim();
    final raw = cleaned.split(RegExp(r'\s+'));
    final tokens = <String>[];
    for (final w in raw) {
      final t = w.trim();
      if (t.isEmpty) continue;
      if (_stop.contains(t)) continue;
      if (t.length < 2 && !_hasTamil(t)) continue;
      tokens.add(t);
    }
    return tokens;
  }

  // Normalise simple English plurals so "children"/"words"/"friends" match.
  String _norm(String w) {
    if (w.length > 4 && w.endsWith('ies')) return '${w.substring(0, w.length - 3)}y';
    if (w.length > 3 && w.endsWith('es')) return w.substring(0, w.length - 2);
    if (w.length > 3 && w.endsWith('s')) return w.substring(0, w.length - 1);
    return w;
  }

  /// Main entry point. Returns up to [limit] results, best first.
  List<SearchResult> search(String query, {int limit = 5}) {
    final tokens = _tokenize(query);
    if (tokens.isEmpty) return const [];

    final normTokens = tokens.map(_norm).toSet();

    // ---- 1. Chapter (topic) voting -------------------------------------
    // chapter number -> accumulated score
    final chapterScore = <int, double>{};

    // (a) synonym table: exact token, normalised token, and adjacent bigrams
    void voteFromSynonyms(String key, double weight) {
      final chapters = kTopicSynonyms[key];
      if (chapters == null) return;
      for (var i = 0; i < chapters.length; i++) {
        // primary chapter (i==0) scores highest, then decays
        final w = weight * (1.0 - i * 0.25);
        chapterScore.update(chapters[i], (v) => v + w, ifAbsent: () => w);
      }
    }

    for (final t in tokens) {
      voteFromSynonyms(t, 6.0);
      voteFromSynonyms(_norm(t), 5.0);
    }
    for (var i = 0; i < tokens.length - 1; i++) {
      voteFromSynonyms('${tokens[i]}${tokens[i + 1]}', 7.0); // e.g. "selfcontrol"
      voteFromSynonyms('${tokens[i]} ${tokens[i + 1]}', 7.0);
    }

    // (b) match tokens directly against chapter (topic) names
    for (final topic in repo.topics) {
      final topicWords = topic.translation
          .toLowerCase()
          .replaceAll(RegExp(r"[^a-z0-9\s]"), ' ')
          .split(RegExp(r'\s+'))
          .where((w) => w.length > 2 && !_stop.contains(w))
          .map(_norm)
          .toSet();
      final tamilName = topic.nameTamil;
      var hit = 0.0;
      for (final t in normTokens) {
        if (topicWords.contains(t)) hit += 4.0;
      }
      if (_hasTamil(query) && tamilName.isNotEmpty) {
        for (final t in tokens) {
          if (_hasTamil(t) && tamilName.contains(t)) hit += 5.0;
        }
      }
      if (hit > 0) {
        chapterScore.update(topic.chapter, (v) => v + hit,
            ifAbsent: () => hit);
      }
    }

    // ---- 2. Score individual kurals ------------------------------------
    final results = <int, SearchResult>{}; // kural number -> best result
    final tamilQuery = _hasTamil(query);

    void addOrKeep(Kural k, double score, String reason) {
      final existing = results[k.number];
      if (existing == null || score > existing.score) {
        results[k.number] = SearchResult(
          kural: k,
          topic: repo.topicForChapter(k.chapter),
          score: score,
          matchReason: reason,
        );
      }
    }

    // (a) from winning chapters: pick the kural whose text best matches the
    //     query keywords; if nothing matches, take the chapter's first kural.
    final sortedChapters = chapterScore.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedChapters.take(6)) {
      final chapter = entry.key;
      final baseTopicScore = entry.value;
      final chapterKurals = repo.kuralsForChapter(chapter);
      if (chapterKurals.isEmpty) continue;

      Kural best = chapterKurals.first;
      double bestKw = -1;
      for (final k in chapterKurals) {
        final kw = _keywordScore(k, normTokens, tokens, tamilQuery);
        if (kw > bestKw) {
          bestKw = kw;
          best = k;
        }
      }
      final topic = repo.topicForChapter(chapter);
      final reason = topic != null
          ? 'Topic: ${topic.translation} (${topic.nameTamil})'
          : 'Topic match';
      addOrKeep(best, baseTopicScore + bestKw, reason);

      // Offer a couple more from the primary chapter for variety.
      if (entry == sortedChapters.first) {
        final extras = List<Kural>.from(chapterKurals)
          ..sort((a, b) => _keywordScore(b, normTokens, tokens, tamilQuery)
              .compareTo(_keywordScore(a, normTokens, tokens, tamilQuery)));
        for (final k in extras.take(3)) {
          final kw = _keywordScore(k, normTokens, tokens, tamilQuery);
          addOrKeep(k, baseTopicScore * 0.5 + kw, reason);
        }
      }
    }

    // (b) global keyword sweep — surfaces strong specific matches even if the
    //     concept wasn't in the synonym table.
    for (final k in repo.kurals) {
      final kw = _keywordScore(k, normTokens, tokens, tamilQuery);
      if (kw >= 4.0) {
        addOrKeep(k, kw, 'Keyword match');
      }
    }

    final ranked = results.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return ranked.take(limit).toList();
  }

  double _keywordScore(
      Kural k, Set<String> normTokens, List<String> tokens, bool tamil) {
    final hay =
        '${k.translation} ${k.couplet} ${k.explanation}'.toLowerCase();
    double score = 0;
    for (final t in normTokens) {
      if (hay.contains(t)) score += 2.0;
    }
    if (tamil) {
      final thay = '${k.line1} ${k.line2} ${k.meaningTamil}';
      for (final t in tokens) {
        if (_hasTamil(t) && thay.contains(t)) score += 3.0;
      }
    }
    return score;
  }
}

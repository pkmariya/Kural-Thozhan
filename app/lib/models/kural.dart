/// A single Thirukkural couplet with its translations and explanations.
class Kural {
  final int number;
  final String line1; // Tamil line 1
  final String line2; // Tamil line 2
  final String translation; // short English translation
  final String couplet; // poetic English couplet
  final String explanation; // English prose meaning
  final String meaningTamil; // Tamil meaning (mv)
  final String transliteration1;
  final String transliteration2;

  const Kural({
    required this.number,
    required this.line1,
    required this.line2,
    required this.translation,
    required this.couplet,
    required this.explanation,
    required this.meaningTamil,
    required this.transliteration1,
    required this.transliteration2,
  });

  /// Chapter (adhikaram) number: 133 chapters, 10 kurals each.
  int get chapter => ((number - 1) ~/ 10) + 1;

  /// The two Tamil lines joined for display.
  String get tamilText => '$line1\n$line2';

  /// The two transliteration lines joined for display.
  String get transliteration => '$transliteration1\n$transliteration2';

  factory Kural.fromJson(Map<String, dynamic> j) {
    return Kural(
      number: j['Number'] as int,
      line1: (j['Line1'] ?? '').toString(),
      line2: (j['Line2'] ?? '').toString(),
      translation: (j['Translation'] ?? '').toString(),
      couplet: (j['couplet'] ?? '').toString(),
      explanation: (j['explanation'] ?? '').toString(),
      meaningTamil: (j['mv'] ?? '').toString(),
      transliteration1: (j['transliteration1'] ?? '').toString(),
      transliteration2: (j['transliteration2'] ?? '').toString(),
    );
  }
}

/// A chapter/topic (adhikaram) of the Thirukkural.
class Topic {
  final int chapter;
  final String nameTamil;
  final String transliteration;
  final String translation; // English topic name, e.g. "Learning"
  final String section; // Virtue / Wealth / Love

  const Topic({
    required this.chapter,
    required this.nameTamil,
    required this.transliteration,
    required this.translation,
    required this.section,
  });

  factory Topic.fromJson(Map<String, dynamic> j) {
    return Topic(
      chapter: j['chapter'] as int,
      nameTamil: (j['name_ta'] ?? '').toString(),
      transliteration: (j['translit'] ?? '').toString(),
      translation: (j['translation'] ?? '').toString(),
      section: (j['section'] ?? '').toString(),
    );
  }
}

/// A search result: the matched Kural plus its topic and why it matched.
class SearchResult {
  final Kural kural;
  final Topic? topic;
  final double score;
  final String matchReason;

  const SearchResult({
    required this.kural,
    required this.topic,
    required this.score,
    required this.matchReason,
  });
}

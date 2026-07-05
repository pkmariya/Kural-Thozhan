import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/kural.dart';

/// Loads the Thirukkural dataset and topic index from bundled assets.
/// Everything is fully offline — no network calls.
class KuralRepository {
  KuralRepository._();
  static final KuralRepository instance = KuralRepository._();

  List<Kural> _kurals = [];
  List<Topic> _topics = [];
  bool _loaded = false;

  List<Kural> get kurals => _kurals;
  List<Topic> get topics => _topics;
  bool get isLoaded => _loaded;

  /// Kurals belonging to a given chapter (adhikaram) number.
  List<Kural> kuralsForChapter(int chapter) =>
      _kurals.where((k) => k.chapter == chapter).toList();

  Topic? topicForChapter(int chapter) {
    for (final t in _topics) {
      if (t.chapter == chapter) return t;
    }
    return null;
  }

  Future<void> load() async {
    if (_loaded) return;

    final kuralRaw = await rootBundle.loadString('assets/data/thirukkural.json');
    final kuralJson = json.decode(kuralRaw) as Map<String, dynamic>;
    final list = (kuralJson['kural'] as List).cast<Map<String, dynamic>>();
    _kurals = list.map(Kural.fromJson).toList()
      ..sort((a, b) => a.number.compareTo(b.number));

    final topicRaw = await rootBundle.loadString('assets/data/topics.json');
    final topicJson = json.decode(topicRaw) as List;
    _topics = topicJson
        .cast<Map<String, dynamic>>()
        .map(Topic.fromJson)
        .toList();

    _loaded = true;
  }
}

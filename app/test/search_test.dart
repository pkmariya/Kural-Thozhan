import 'package:flutter_test/flutter_test.dart';
import 'package:kural_thozhan/services/kural_repository.dart';
import 'package:kural_thozhan/services/search_service.dart';

/// Verifies the offline search maps common concepts to the right adhikaram.
/// Run with:  flutter test
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final repo = KuralRepository.instance;
  late SearchService search;

  setUpAll(() async {
    await repo.load();
    search = SearchService(repo);
  });

  test('dataset loads fully', () {
    expect(repo.kurals.length, 1330);
    expect(repo.topics.length, 133);
  });

  // query -> expected chapter (adhikaram) of the top result
  final cases = <String, int>{
    'Education': 40, // Learning / கல்வி
    'What is education': 40,
    'Love': 8, // The Possession of Love / அன்புடைமை
    'good governance': 39, // The Greatness of a King / இறைமாட்சி
    'What is a good governance': 39,
    'Kindness': 25, // Compassion / அருளுடைமை
    'anger': 31, // Restraining Anger / வெகுளாமை
    'friendship': 79, // Friendship / நட்பு
    'wealth': 76, // Way of Accumulating Wealth
    'children': 7, // The Wealth of Children
    'gambling': 94,
    'rain': 2,
  };

  cases.forEach((query, expectedChapter) {
    test('“$query” -> chapter $expectedChapter', () {
      final results = search.search(query);
      expect(results, isNotEmpty, reason: 'no results for "$query"');
      expect(results.first.kural.chapter, expectedChapter,
          reason: 'top result for "$query" was chapter '
              '${results.first.kural.chapter} (#${results.first.kural.number})');
    });
  });

  test('empty query returns nothing', () {
    expect(search.search('   '), isEmpty);
  });
}

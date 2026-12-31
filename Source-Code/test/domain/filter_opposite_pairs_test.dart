import 'package:flutter_test/flutter_test.dart';
import 'package:oppor/data/datasources/opposite_words_local_data.dart';
import 'package:oppor/domain/entities/word_enums.dart';
import 'package:oppor/domain/usecases/filter_opposite_pairs.dart';

void main() {
  const filter = FilterOppositePairs();

  group('FilterOppositePairs', () {
    test('returns all pairs sorted alphabetically by default', () {
      final result = filter(pairs: kOppositePairsDataset);
      expect(result.length, kOppositePairsDataset.length);
      expect(result.first.word.compareTo(result.last.word) < 0, isTrue);
    });

    test('matches word, opposite, definition, and synonym queries', () {
      final byWord = filter(pairs: kOppositePairsDataset, query: 'ancient');
      expect(byWord.any((p) => p.word == 'Ancient'), isTrue);

      final byOpposite = filter(pairs: kOppositePairsDataset, query: 'nadir');
      expect(byOpposite.any((p) => p.opposite == 'Nadir'), isTrue);

      final bySynonym = filter(pairs: kOppositePairsDataset, query: 'courageous');
      expect(bySynonym.any((p) => p.word == 'Brave'), isTrue);
    });

    test('filters by category and difficulty together', () {
      final result = filter(
        pairs: kOppositePairsDataset,
        category: WordCategory.academic,
        difficulty: DifficultyLevel.advanced,
      );
      expect(result, isNotEmpty);
      for (final pair in result) {
        expect(pair.category, WordCategory.academic);
        expect(pair.difficulty, DifficultyLevel.advanced);
      }
    });

    test('respects onlyIds and excludeIds sets', () {
      final only = filter(
        pairs: kOppositePairsDataset,
        onlyIds: const <String>{'ev_01', 'em_01'},
      );
      expect(only.map((p) => p.id).toSet(), const <String>{'ev_01', 'em_01'});

      final excluded = filter(
        pairs: kOppositePairsDataset,
        excludeIds: const <String>{'ev_01'},
      );
      expect(excluded.any((p) => p.id == 'ev_01'), isFalse);
      expect(excluded.length, kOppositePairsDataset.length - 1);
    });
  });
}

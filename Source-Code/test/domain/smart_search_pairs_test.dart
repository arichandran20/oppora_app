import 'package:flutter_test/flutter_test.dart';
import 'package:oppor/data/datasources/opposite_words_local_data.dart';
import 'package:oppor/domain/usecases/smart_search_pairs.dart';

void main() {
  const search = SmartSearchPairs();

  group('SmartSearchPairs', () {
    test('ranks exact word and exact opposite matches at the top', () {
      final byWord = search(pairs: kOppositePairsDataset, rawQuery: 'Brave');
      expect(byWord, isNotEmpty);
      expect(byWord.first.pair.word, 'Brave');
      expect(byWord.first.matchType, SearchMatchType.exactWord);
      expect(byWord.first.spotlightAnswerWord, 'Cowardly');

      final byOpp = search(pairs: kOppositePairsDataset, rawQuery: 'cowardly');
      expect(byOpp, isNotEmpty);
      expect(byOpp.first.pair.opposite, 'Cowardly');
      expect(byOpp.first.matchType, SearchMatchType.exactOpposite);
      expect(byOpp.first.spotlightAnswerWord, 'Brave');
    });

    test('strips conversational stop words like "opposite of calm"', () {
      final results = search(
        pairs: kOppositePairsDataset,
        rawQuery: 'What is the opposite of calm?',
      );
      expect(results, isNotEmpty);
      expect(results.first.pair.word, 'Calm');
      expect(results.first.spotlightAnswerWord, 'Anxious');
    });

    test('tolerates spelling typos via fuzzy matching', () {
      final ancient = search(pairs: kOppositePairsDataset, rawQuery: 'ancent');
      expect(ancient, isNotEmpty);
      expect(ancient.first.pair.word, 'Ancient');
      expect(ancient.first.isFuzzy, isTrue);

      final generous =
          search(pairs: kOppositePairsDataset, rawQuery: 'genrous');
      expect(generous, isNotEmpty);
      expect(generous.first.pair.word, 'Generous');
    });

    test('finds opposite pairs via synonym matching', () {
      final results = search(
        pairs: kOppositePairsDataset,
        rawQuery: 'courageous',
      );
      expect(results, isNotEmpty);
      expect(results.first.pair.word, 'Brave');
      expect(results.first.matchType, SearchMatchType.synonym);
    });

    test('returns empty list for blank or whitespace query', () {
      expect(search(pairs: kOppositePairsDataset, rawQuery: '   '), isEmpty);
    });
  });
}

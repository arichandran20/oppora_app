import '../entities/opposite_pair.dart';
import '../entities/word_enums.dart';

/// Pure domain use case for searching, filtering, and sorting opposite word pairs.
class FilterOppositePairs {
  const FilterOppositePairs();

  List<OppositePair> call({
    required List<OppositePair> pairs,
    String query = '',
    WordCategory? category,
    DifficultyLevel? difficulty,
    PartOfSpeech? partOfSpeech,
    Set<String>? onlyIds,
    Set<String>? excludeIds,
    PairSortOrder sortOrder = PairSortOrder.alphabetical,
  }) {
    final filtered = pairs.where((pair) {
      if (category != null && pair.category != category) return false;
      if (difficulty != null && pair.difficulty != difficulty) return false;
      if (partOfSpeech != null && pair.partOfSpeech != partOfSpeech) {
        return false;
      }
      if (onlyIds != null && !onlyIds.contains(pair.id)) return false;
      if (excludeIds != null && excludeIds.contains(pair.id)) return false;
      return pair.matchesQuery(query);
    }).toList();

    switch (sortOrder) {
      case PairSortOrder.alphabetical:
        filtered.sort((a, b) => a.word.compareTo(b.word));
      case PairSortOrder.reverseAlphabetical:
        filtered.sort((a, b) => b.word.compareTo(a.word));
      case PairSortOrder.difficulty:
        filtered.sort((a, b) {
          final levelCmp = a.difficulty.index.compareTo(b.difficulty.index);
          return levelCmp != 0 ? levelCmp : a.word.compareTo(b.word);
        });
      case PairSortOrder.category:
        filtered.sort((a, b) {
          final catCmp = a.category.index.compareTo(b.category.index);
          return catCmp != 0 ? catCmp : a.word.compareTo(b.word);
        });
    }

    return filtered;
  }
}

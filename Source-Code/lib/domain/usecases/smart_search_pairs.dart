import 'dart:math' as math;

import '../entities/opposite_pair.dart';
import '../entities/word_enums.dart';

enum SearchMatchType {
  exactWord('Exact match'),
  exactOpposite('Opposite match'),
  prefix('Starts with'),
  synonym('Synonym match'),
  fuzzy('Fuzzy match'),
  contains('Word match'),
  category('Category match'),
  definition('In meaning'),
  example('In example');

  const SearchMatchType(this.label);

  final String label;
}

class SearchMatch {
  const SearchMatch({
    required this.pair,
    required this.score,
    required this.matchType,
    required this.matchedTerm,
  });

  final OppositePair pair;
  final int score;
  final SearchMatchType matchType;
  final String matchedTerm;

  bool get isFuzzy => matchType == SearchMatchType.fuzzy;

  bool get isInstantAnswer =>
      matchType == SearchMatchType.exactWord ||
      matchType == SearchMatchType.exactOpposite ||
      matchType == SearchMatchType.synonym ||
      matchType == SearchMatchType.prefix ||
      matchType == SearchMatchType.fuzzy;

  /// Returns the opposite word corresponding to whichever side matched best.
  String get spotlightQueryWord {
    final m = matchedTerm.toLowerCase();
    if (m == pair.opposite.toLowerCase()) return pair.opposite;
    return pair.word;
  }

  String get spotlightAnswerWord {
    final m = matchedTerm.toLowerCase();
    if (m == pair.opposite.toLowerCase()) return pair.word;
    return pair.opposite;
  }
}

/// Pure domain use case for instant, relevance-ranked, typo-tolerant
/// opposite-word search supporting natural prompts like "opposite of calm".
class SmartSearchPairs {
  const SmartSearchPairs();

  static const Set<String> _stopWords = <String>{
    'opposite',
    'opposites',
    'antonym',
    'antonyms',
    'of',
    'for',
    'the',
    'a',
    'an',
    'is',
    'what',
    'word',
    'words',
    'find',
    'mean',
    'meaning',
    'to',
  };

  /// Strips conversational filler words so queries like "opposite of brave"
  /// resolve directly to "brave".
  String normalizeQuery(String rawQuery) {
    final cleaned = rawQuery
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s\-]'), ' ')
        .trim();
    if (cleaned.isEmpty) return '';

    final tokens = cleaned
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final meaningful = tokens.where((t) => !_stopWords.contains(t)).toList();

    // If user typed ONLY stop words (e.g. "opposite"), keep original cleaned.
    return (meaningful.isNotEmpty ? meaningful : tokens).join(' ');
  }

  List<SearchMatch> call({
    required List<OppositePair> pairs,
    required String rawQuery,
    WordCategory? category,
    DifficultyLevel? difficulty,
    PartOfSpeech? partOfSpeech,
  }) {
    final query = normalizeQuery(rawQuery);
    if (query.isEmpty) return const <SearchMatch>[];

    final matches = <SearchMatch>[];

    for (final pair in pairs) {
      if (category != null && pair.category != category) continue;
      if (difficulty != null && pair.difficulty != difficulty) continue;
      if (partOfSpeech != null && pair.partOfSpeech != partOfSpeech) continue;

      final match = _scorePair(pair, query);
      if (match != null) {
        matches.add(match);
      }
    }

    matches.sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      return scoreCmp != 0 ? scoreCmp : a.pair.word.compareTo(b.pair.word);
    });

    return matches;
  }

  SearchMatch? _scorePair(OppositePair pair, String query) {
    final word = pair.word.toLowerCase();
    final opp = pair.opposite.toLowerCase();

    // 1. Exact matches
    if (word == query) {
      return SearchMatch(
        pair: pair,
        score: 100,
        matchType: SearchMatchType.exactWord,
        matchedTerm: pair.word,
      );
    }
    if (opp == query) {
      return SearchMatch(
        pair: pair,
        score: 98,
        matchType: SearchMatchType.exactOpposite,
        matchedTerm: pair.opposite,
      );
    }

    // 2. Prefix matches on main pair
    if (word.startsWith(query)) {
      return SearchMatch(
        pair: pair,
        score: 86,
        matchType: SearchMatchType.prefix,
        matchedTerm: pair.word,
      );
    }
    if (opp.startsWith(query)) {
      return SearchMatch(
        pair: pair,
        score: 84,
        matchType: SearchMatchType.prefix,
        matchedTerm: pair.opposite,
      );
    }

    // 3. Synonym exact & prefix matches
    for (final syn in pair.wordSynonyms) {
      final s = syn.toLowerCase();
      if (s == query) {
        return SearchMatch(
          pair: pair,
          score: 76,
          matchType: SearchMatchType.synonym,
          matchedTerm: pair.word,
        );
      }
      if (s.startsWith(query)) {
        return SearchMatch(
          pair: pair,
          score: 68,
          matchType: SearchMatchType.synonym,
          matchedTerm: pair.word,
        );
      }
    }
    for (final syn in pair.oppositeSynonyms) {
      final s = syn.toLowerCase();
      if (s == query) {
        return SearchMatch(
          pair: pair,
          score: 74,
          matchType: SearchMatchType.synonym,
          matchedTerm: pair.opposite,
        );
      }
      if (s.startsWith(query)) {
        return SearchMatch(
          pair: pair,
          score: 66,
          matchType: SearchMatchType.synonym,
          matchedTerm: pair.opposite,
        );
      }
    }

    // 4. Substring on word / opposite / synonyms
    if (word.contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 58,
        matchType: SearchMatchType.contains,
        matchedTerm: pair.word,
      );
    }
    if (opp.contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 56,
        matchType: SearchMatchType.contains,
        matchedTerm: pair.opposite,
      );
    }

    // 5. Typo-tolerant fuzzy match (Levenshtein distance) on single words
    if (!query.contains(' ') && query.length >= 3) {
      final wordDist = _levenshtein(query, word);
      final oppDist = _levenshtein(query, opp);
      final maxAllowed = query.length >= 6 ? 2 : 1;

      if (wordDist <= maxAllowed || oppDist <= maxAllowed) {
        final pickOpp = oppDist < wordDist;
        final bestDist = pickOpp ? oppDist : wordDist;
        return SearchMatch(
          pair: pair,
          score: bestDist == 1 ? 52 : 42,
          matchType: SearchMatchType.fuzzy,
          matchedTerm: pickOpp ? pair.opposite : pair.word,
        );
      }

      // Fuzzy match against synonyms
      for (final syn in pair.wordSynonyms) {
        final d = _levenshtein(query, syn.toLowerCase());
        if (d <= maxAllowed) {
          return SearchMatch(
            pair: pair,
            score: 40,
            matchType: SearchMatchType.fuzzy,
            matchedTerm: pair.word,
          );
        }
      }
      for (final syn in pair.oppositeSynonyms) {
        final d = _levenshtein(query, syn.toLowerCase());
        if (d <= maxAllowed) {
          return SearchMatch(
            pair: pair,
            score: 38,
            matchType: SearchMatchType.fuzzy,
            matchedTerm: pair.opposite,
          );
        }
      }
    }

    // 6. Category or part-of-speech match
    if (pair.category.label.toLowerCase().contains(query) ||
        pair.partOfSpeech.id.toLowerCase().contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 34,
        matchType: SearchMatchType.category,
        matchedTerm: pair.word,
      );
    }

    // 7. Definition match
    if (pair.wordDefinition.toLowerCase().contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 28,
        matchType: SearchMatchType.definition,
        matchedTerm: pair.word,
      );
    }
    if (pair.oppositeDefinition.toLowerCase().contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 26,
        matchType: SearchMatchType.definition,
        matchedTerm: pair.opposite,
      );
    }

    // 8. Example sentence match
    if (pair.wordExample.toLowerCase().contains(query) ||
        pair.oppositeExample.toLowerCase().contains(query)) {
      return SearchMatch(
        pair: pair,
        score: 20,
        matchType: SearchMatchType.example,
        matchedTerm: pair.word,
      );
    }

    // 9. Multi-token fallback (all tokens appear somewhere in combined text)
    if (query.contains(' ')) {
      final tokens = query.split(' ').where((t) => t.isNotEmpty).toList();
      final haystack = '${pair.word} ${pair.opposite} ${pair.wordDefinition} '
              '${pair.oppositeDefinition} ${pair.wordSynonyms.join(' ')} '
              '${pair.oppositeSynonyms.join(' ')}'
          .toLowerCase();
      if (tokens.isNotEmpty && tokens.every(haystack.contains)) {
        return SearchMatch(
          pair: pair,
          score: 30,
          matchType: SearchMatchType.contains,
          matchedTerm: pair.word,
        );
      }
    }

    return null;
  }

  /// Standard iterative Levenshtein edit distance between two lowercase strings.
  int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final temp = prev;
      prev = curr;
      curr = temp;
    }

    return prev[b.length];
  }
}

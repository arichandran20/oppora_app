import 'word_enums.dart';

/// Core domain entity representing an English word and its opposite pair.
class OppositePair {
  const OppositePair({
    required this.id,
    required this.word,
    required this.opposite,
    required this.wordPhonetic,
    required this.oppositePhonetic,
    required this.partOfSpeech,
    required this.category,
    required this.difficulty,
    required this.wordDefinition,
    required this.oppositeDefinition,
    required this.wordExample,
    required this.oppositeExample,
    required this.usageTip,
    required this.wordSynonyms,
    required this.oppositeSynonyms,
  });

  final String id;
  final String word;
  final String opposite;
  final String wordPhonetic;
  final String oppositePhonetic;
  final PartOfSpeech partOfSpeech;
  final WordCategory category;
  final DifficultyLevel difficulty;
  final String wordDefinition;
  final String oppositeDefinition;
  final String wordExample;
  final String oppositeExample;
  final String usageTip;
  final List<String> wordSynonyms;
  final List<String> oppositeSynonyms;

  /// Checks whether this pair matches a free-text query across words, definitions, examples, and synonyms.
  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    return word.toLowerCase().contains(query) ||
        opposite.toLowerCase().contains(query) ||
        wordDefinition.toLowerCase().contains(query) ||
        oppositeDefinition.toLowerCase().contains(query) ||
        wordExample.toLowerCase().contains(query) ||
        oppositeExample.toLowerCase().contains(query) ||
        category.label.toLowerCase().contains(query) ||
        partOfSpeech.id.toLowerCase().contains(query) ||
        wordSynonyms.any((s) => s.toLowerCase().contains(query)) ||
        oppositeSynonyms.any((s) => s.toLowerCase().contains(query));
  }

  /// Returns a reversed view of the pair (swapping word and opposite) for bidirectional practice.
  OppositePair swapped() {
    return OppositePair(
      id: id,
      word: opposite,
      opposite: word,
      wordPhonetic: oppositePhonetic,
      oppositePhonetic: wordPhonetic,
      partOfSpeech: partOfSpeech,
      category: category,
      difficulty: difficulty,
      wordDefinition: oppositeDefinition,
      oppositeDefinition: wordDefinition,
      wordExample: oppositeExample,
      oppositeExample: wordExample,
      usageTip: usageTip,
      wordSynonyms: oppositeSynonyms,
      oppositeSynonyms: wordSynonyms,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'word': word,
      'opposite': opposite,
      'wordPhonetic': wordPhonetic,
      'oppositePhonetic': oppositePhonetic,
      'partOfSpeech': partOfSpeech.id,
      'category': category.id,
      'difficulty': difficulty.id,
      'wordDefinition': wordDefinition,
      'oppositeDefinition': oppositeDefinition,
      'wordExample': wordExample,
      'oppositeExample': oppositeExample,
      'usageTip': usageTip,
      'wordSynonyms': wordSynonyms,
      'oppositeSynonyms': oppositeSynonyms,
    };
  }

  factory OppositePair.fromJson(Map<String, dynamic> json) {
    List<String> toStringList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
      }
      return const <String>[];
    }

    return OppositePair(
      id: json['id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      opposite: json['opposite'] as String? ?? '',
      wordPhonetic: json['wordPhonetic'] as String? ?? '',
      oppositePhonetic: json['oppositePhonetic'] as String? ?? '',
      partOfSpeech: PartOfSpeech.fromId(json['partOfSpeech'] as String? ?? 'adjective'),
      category: WordCategory.fromId(json['category'] as String? ?? 'everyday'),
      difficulty: DifficultyLevel.fromId(json['difficulty'] as String? ?? 'beginner'),
      wordDefinition: json['wordDefinition'] as String? ?? '',
      oppositeDefinition: json['oppositeDefinition'] as String? ?? '',
      wordExample: json['wordExample'] as String? ?? '',
      oppositeExample: json['oppositeExample'] as String? ?? '',
      usageTip: json['usageTip'] as String? ?? '',
      wordSynonyms: toStringList(json['wordSynonyms']),
      oppositeSynonyms: toStringList(json['oppositeSynonyms']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is OppositePair && other.id == id);

  @override
  int get hashCode => id.hashCode;
}

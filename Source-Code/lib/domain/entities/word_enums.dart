enum WordCategory {
  emotions('emotions', 'Emotions', 'Feelings, traits & social tone'),
  actions('actions', 'Actions', 'Verbs of motion, change & choice'),
  nature('nature', 'Nature', 'Physical world, weather & space'),
  academic('academic', 'Education', 'School, study, logic & formal prose'),
  everyday('everyday', 'Daily Life', 'Everyday routines & common descriptions'),
  time('time', 'Time & Change', 'Duration, sequence & frequency');

  const WordCategory(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static WordCategory fromId(String id) {
    return WordCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => WordCategory.everyday,
    );
  }
}

enum DifficultyLevel {
  beginner('beginner', 'Beginner', 'Core A1–A2 vocabulary'),
  intermediate('intermediate', 'Intermediate', 'Everyday B1–B2 fluency'),
  advanced('advanced', 'Advanced', 'Academic C1–C2 precision');

  const DifficultyLevel(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static DifficultyLevel fromId(String id) {
    return DifficultyLevel.values.firstWhere(
      (l) => l.id == id,
      orElse: () => DifficultyLevel.beginner,
    );
  }
}

enum PartOfSpeech {
  adjective('adjective', 'adj.'),
  verb('verb', 'v.'),
  noun('noun', 'n.'),
  adverb('adverb', 'adv.');

  const PartOfSpeech(this.id, this.abbreviation);

  final String id;
  final String abbreviation;

  static PartOfSpeech fromId(String id) {
    return PartOfSpeech.values.firstWhere(
      (p) => p.id == id,
      orElse: () => PartOfSpeech.adjective,
    );
  }
}

enum QuizMode {
  wordToOpposite('word_to_opposite', '4-Option MCQ', 'Pick the opposite from 4 choices (A–D)'),
  fillInBlank('fill_in_blank', 'Context Blank', 'Choose the right word in a sentence'),
  trueFalse('true_false', 'True or False', 'Judge whether two words are opposites'),
  mixed('mixed', 'Mixed Challenge', 'A balanced blend of all question types');

  const QuizMode(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static QuizMode fromId(String id) {
    return QuizMode.values.firstWhere(
      (m) => m.id == id,
      orElse: () => QuizMode.mixed,
    );
  }
}

enum FlashcardDeckFilter {
  all('All Pairs'),
  saved('Saved Only'),
  unmastered('To Learn'),
  mastered('Mastered');

  const FlashcardDeckFilter(this.label);

  final String label;
}

enum PairSortOrder {
  alphabetical('A – Z'),
  reverseAlphabetical('Z – A'),
  difficulty('Level'),
  category('Category');

  const PairSortOrder(this.label);

  final String label;
}

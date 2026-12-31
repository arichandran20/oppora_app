import 'opposite_pair.dart';
import 'word_enums.dart';

enum QuestionKind {
  multipleChoice,
  fillInBlank,
  trueFalse,
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.pair,
    required this.kind,
    required this.promptLabel,
    required this.promptText,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.helperHint,
    this.candidateOpposite,
  });

  final String id;
  final OppositePair pair;
  final QuestionKind kind;
  final String promptLabel;
  final String promptText;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? helperHint;
  final String? candidateOpposite;

  String get correctAnswer => options[correctIndex];

  bool isCorrectChoice(int selectedIndex) => selectedIndex == correctIndex;

  QuizMode get modeTag {
    return switch (kind) {
      QuestionKind.multipleChoice => QuizMode.wordToOpposite,
      QuestionKind.fillInBlank => QuizMode.fillInBlank,
      QuestionKind.trueFalse => QuizMode.trueFalse,
    };
  }
}

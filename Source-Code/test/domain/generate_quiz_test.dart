import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:oppor/data/datasources/opposite_words_local_data.dart';
import 'package:oppor/domain/entities/quiz_question.dart';
import 'package:oppor/domain/entities/word_enums.dart';
import 'package:oppor/domain/usecases/generate_quiz.dart';

void main() {
  const generator = GenerateQuiz();

  group('GenerateQuiz', () {
    test('generates requested number of unique mixed questions', () {
      final questions = generator(
        allPairs: kOppositePairsDataset,
        pool: kOppositePairsDataset,
        mode: QuizMode.mixed,
        count: 9,
        random: Random(42),
      );

      expect(questions.length, 9);
      expect(questions.any((q) => q.kind == QuestionKind.multipleChoice), isTrue);
      expect(questions.any((q) => q.kind == QuestionKind.fillInBlank), isTrue);
      expect(questions.any((q) => q.kind == QuestionKind.trueFalse), isTrue);

      for (final q in questions) {
        expect(q.correctIndex >= 0 && q.correctIndex < q.options.length, isTrue);
        expect(q.options.toSet().length, q.options.length);
      }
    });

    test('multiple choice contains exact opposite as correct answer', () {
      final questions = generator(
        allPairs: kOppositePairsDataset,
        pool: kOppositePairsDataset,
        mode: QuizMode.wordToOpposite,
        count: 10,
        random: Random(7),
      );

      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.correctAnswer, q.pair.opposite);
      }
    });

    test('fill-in-the-blank masks target word in sentence', () {
      final questions = generator(
        allPairs: kOppositePairsDataset,
        pool: kOppositePairsDataset,
        mode: QuizMode.fillInBlank,
        count: 10,
        random: Random(11),
      );

      for (final q in questions) {
        expect(q.promptText.contains('________'), isTrue);
        expect(q.options.length, 4);
        expect(q.correctAnswer, q.pair.opposite);
      }
    });

    test('true/false produces two choices and valid explanation', () {
      final questions = generator(
        allPairs: kOppositePairsDataset,
        pool: kOppositePairsDataset,
        mode: QuizMode.trueFalse,
        count: 8,
        random: Random(3),
      );

      for (final q in questions) {
        expect(q.options, const <String>['True', 'False']);
        expect(q.explanation, isNotEmpty);
      }
    });
  });
}

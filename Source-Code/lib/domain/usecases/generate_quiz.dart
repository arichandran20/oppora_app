import 'dart:math';

import '../../core/utils/text_highlight.dart';
import '../entities/opposite_pair.dart';
import '../entities/quiz_question.dart';
import '../entities/word_enums.dart';

/// Pure domain use case that generates interactive quizzes from opposite word pairs.
class GenerateQuiz {
  const GenerateQuiz();

  List<QuizQuestion> call({
    required List<OppositePair> allPairs,
    required List<OppositePair> pool,
    required QuizMode mode,
    required int count,
    Random? random,
  }) {
    if (pool.isEmpty || allPairs.length < 2) {
      return const <QuizQuestion>[];
    }

    final rng = random ?? Random();
    final shuffledPool = List<OppositePair>.of(pool)..shuffle(rng);
    final selected = shuffledPool.take(count.clamp(1, shuffledPool.length));

    final questions = <QuizQuestion>[];
    var idx = 0;

    for (final rawPair in selected) {
      // Randomly swap direction half the time for richer bidirectional recall.
      final pair = rng.nextBool() ? rawPair.swapped() : rawPair;

      final kind = switch (mode) {
        QuizMode.wordToOpposite => QuestionKind.multipleChoice,
        QuizMode.fillInBlank => QuestionKind.fillInBlank,
        QuizMode.trueFalse => QuestionKind.trueFalse,
        QuizMode.mixed => switch (idx % 3) {
            0 => QuestionKind.multipleChoice,
            1 => QuestionKind.fillInBlank,
            _ => QuestionKind.trueFalse,
          },
      };

      final question = switch (kind) {
        QuestionKind.multipleChoice =>
          _buildMultipleChoice(pair, allPairs, idx, rng),
        QuestionKind.fillInBlank =>
          _buildFillInBlank(pair, allPairs, idx, rng),
        QuestionKind.trueFalse => _buildTrueFalse(pair, allPairs, idx, rng),
      };

      questions.add(question);
      idx++;
    }

    return questions;
  }

  QuizQuestion _buildMultipleChoice(
    OppositePair pair,
    List<OppositePair> allPairs,
    int index,
    Random rng,
  ) {
    final distractors = _pickDistractors(
      target: pair,
      correctWord: pair.opposite,
      allPairs: allPairs,
      count: 3,
      rng: rng,
    );

    final options = <String>[pair.opposite, ...distractors]..shuffle(rng);
    final correctIndex = options.indexOf(pair.opposite);

    return QuizQuestion(
      id: 'q_${index}_${pair.id}_mc',
      pair: pair,
      kind: QuestionKind.multipleChoice,
      promptLabel: 'Choose the opposite of',
      promptText: pair.word,
      helperHint: '${pair.partOfSpeech.abbreviation}  •  ${pair.wordDefinition}',
      options: options,
      correctIndex: correctIndex,
      explanation:
          '"${pair.opposite}" is the opposite of "${pair.word}". Example: ${pair.oppositeExample}',
    );
  }

  QuizQuestion _buildFillInBlank(
    OppositePair pair,
    List<OppositePair> allPairs,
    int index,
    Random rng,
  ) {
    final sentence = maskWordInSentence(
      sentence: pair.oppositeExample,
      target: pair.opposite,
    );

    final distractors = _pickDistractors(
      target: pair,
      correctWord: pair.opposite,
      allPairs: allPairs,
      count: 3,
      rng: rng,
      includeSelfWord: true,
    );

    final options = <String>[pair.opposite, ...distractors]..shuffle(rng);
    final correctIndex = options.indexOf(pair.opposite);

    return QuizQuestion(
      id: 'q_${index}_${pair.id}_fib',
      pair: pair,
      kind: QuestionKind.fillInBlank,
      promptLabel: 'Complete with the opposite of "${pair.word}"',
      promptText: sentence,
      helperHint: 'Meaning: ${pair.oppositeDefinition}',
      options: options,
      correctIndex: correctIndex,
      explanation:
          'Correct word: "${pair.opposite}" (${pair.oppositeDefinition}). Opposite of "${pair.word}".',
    );
  }

  QuizQuestion _buildTrueFalse(
    OppositePair pair,
    List<OppositePair> allPairs,
    int index,
    Random rng,
  ) {
    final showRealOpposite = rng.nextBool();
    String candidate;
    var usedSynonymTrap = false;

    if (showRealOpposite) {
      candidate = pair.opposite;
    } else if (pair.wordSynonyms.isNotEmpty && rng.nextInt(3) == 0) {
      // Pedagogical synonym trap: tests whether learners confuse similar vs opposite!
      candidate = pair.wordSynonyms[rng.nextInt(pair.wordSynonyms.length)];
      candidate = candidate[0].toUpperCase() + candidate.substring(1);
      usedSynonymTrap = true;
    } else {
      candidate = _pickDistractors(
        target: pair,
        correctWord: pair.opposite,
        allPairs: allPairs,
        count: 1,
        rng: rng,
      ).first;
    }

    final options = <String>['True', 'False'];
    final correctIndex = showRealOpposite ? 0 : 1;

    final explanation = showRealOpposite
        ? 'True! "${pair.word}" and "${pair.opposite}" are opposites. Example: ${pair.oppositeExample}'
        : usedSynonymTrap
            ? 'False — "$candidate" is a synonym (similar meaning) of "${pair.word}", not its opposite! The opposite is "${pair.opposite}".'
            : 'False — "$candidate" is not the opposite of "${pair.word}". The correct opposite is "${pair.opposite}".';

    return QuizQuestion(
      id: 'q_${index}_${pair.id}_tf',
      pair: pair,
      kind: QuestionKind.trueFalse,
      promptLabel: 'Are these two words opposites?',
      promptText: '${pair.word}  ↔  $candidate',
      helperHint: '${pair.word} ${pair.wordPhonetic}: ${pair.wordDefinition}',
      options: options,
      correctIndex: correctIndex,
      candidateOpposite: candidate,
      explanation: explanation,
    );
  }

  List<String> _pickDistractors({
    required OppositePair target,
    required String correctWord,
    required List<OppositePair> allPairs,
    required int count,
    required Random rng,
    bool includeSelfWord = false,
  }) {
    final excluded = <String>{
      correctWord.toLowerCase(),
      if (!includeSelfWord) target.word.toLowerCase(),
    };

    // Prioritize same part of speech and same category for pedagogically fair distractors.
    final samePosAndCat = <String>[];
    final samePos = <String>[];
    final others = <String>[];

    for (final item in allPairs) {
      if (item.id == target.id) continue;
      final bucket = item.partOfSpeech == target.partOfSpeech
          ? (item.category == target.category ? samePosAndCat : samePos)
          : others;
      bucket.add(item.word);
      bucket.add(item.opposite);
    }

    samePosAndCat.shuffle(rng);
    samePos.shuffle(rng);
    others.shuffle(rng);

    final result = <String>[];
    if (includeSelfWord && !excluded.contains(target.word.toLowerCase())) {
      result.add(target.word);
      excluded.add(target.word.toLowerCase());
    }

    for (final candidate in <String>[...samePosAndCat, ...samePos, ...others]) {
      if (result.length >= count) break;
      final lower = candidate.toLowerCase();
      if (!excluded.contains(lower)) {
        result.add(candidate);
        excluded.add(lower);
      }
    }

    return result;
  }
}

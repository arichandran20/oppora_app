import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/quiz_results_view.dart';
import 'fill_blanks_screen.dart';
import 'match_game_screen.dart';
import 'word_scramble_screen.dart';

enum _QuizStage { setup, active, results }

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  _QuizStage _stage = _QuizStage.setup;

  // Setup choices — default to dedicated 4-option MCQ quiz
  QuizMode _selectedMode = QuizMode.wordToOpposite;
  WordCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  int _questionCount = AppConstants.defaultQuizLength;
  bool _savedOnly = false;
  bool _isTimedMode = false;
  int _secondsPerQuestion = 15;

  // Active quiz state
  int _lastQuizToken = -1;
  List<QuizQuestion> _questions = const <QuizQuestion>[];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _answered = false;
  bool _timedOut = false;
  bool _showHint = false;
  int _correctCount = 0;
  int _scorePoints = 0;
  int _lastEarnedPoints = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  int _remainingSeconds = 15;
  Timer? _questionTimer;
  final List<QuizAnswerRecord> _answers = <QuizAnswerRecord>[];
  QuizResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _syncPresetIfNeeded();
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    super.dispose();
  }

  void _syncPresetIfNeeded() {
    final token = widget.controller.quizSessionToken;
    if (token == _lastQuizToken) return;
    _lastQuizToken = token;
    if (token > 0) {
      _questionTimer?.cancel();
      if (widget.controller.quizPresetMode != null) {
        _selectedMode = widget.controller.quizPresetMode!;
      }
      if (widget.controller.quizPresetDifficulty != null) {
        _selectedDifficulty = widget.controller.quizPresetDifficulty;
      }
      _isTimedMode = widget.controller.quizPresetTimed;
      _savedOnly = widget.controller.quizPresetSavedOnly;
      _stage = _QuizStage.setup;
    }
  }

  void _startQuestionTimer() {
    _questionTimer?.cancel();
    if (!_isTimedMode || _stage != _QuizStage.active || _answered) return;

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _stage != _QuizStage.active || _answered) {
        _questionTimer?.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        _questionTimer?.cancel();
        _handleTimeout();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _handleTimeout() {
    if (_answered || _questions.isEmpty) return;
    final question = _questions[_currentIndex];

    setState(() {
      _remainingSeconds = 0;
      _selectedOptionIndex = null;
      _answered = true;
      _timedOut = true;
      _lastEarnedPoints = 0;
      _currentStreak = 0;
      _answers.add(
        QuizAnswerRecord(
          pairId: question.pair.id,
          prompt: question.promptText,
          selectedAnswer: 'Time ran out',
          correctAnswer: question.correctAnswer,
          isCorrect: false,
          explanation: question.explanation,
        ),
      );
    });
  }

  void _startQuiz({Set<String>? onlyIds}) {
    final generated = widget.controller.createQuiz(
      mode: _selectedMode,
      questionCount: onlyIds != null ? onlyIds.length : _questionCount,
      category: onlyIds != null ? null : _selectedCategory,
      difficulty: onlyIds != null ? null : _selectedDifficulty,
      savedOnly: onlyIds != null ? false : _savedOnly,
      onlyIds: onlyIds,
    );

    if (generated.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'No word pairs match your selection. Try broadening your filters.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _questions = generated;
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _answered = false;
      _timedOut = false;
      _showHint = false;
      _correctCount = 0;
      _scorePoints = 0;
      _lastEarnedPoints = 0;
      _currentStreak = 0;
      _bestStreak = 0;
      _remainingSeconds = _secondsPerQuestion;
      _answers.clear();
      _lastResult = null;
      _stage = _QuizStage.active;
    });

    _startQuestionTimer();
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    _questionTimer?.cancel();
    final question = _questions[_currentIndex];
    final isCorrect = question.isCorrectChoice(index);

    var earned = 0;
    if (isCorrect) {
      final speedBonus = _isTimedMode && _secondsPerQuestion > 0
          ? ((_remainingSeconds / _secondsPerQuestion) * 50).round()
          : 0;
      final streakBonus = _currentStreak * 10;
      earned = 100 + speedBonus + streakBonus;
    }

    setState(() {
      _selectedOptionIndex = index;
      _answered = true;
      _timedOut = false;
      _lastEarnedPoints = earned;
      if (isCorrect) {
        _correctCount++;
        _scorePoints += earned;
        _currentStreak++;
        if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
      } else {
        _currentStreak = 0;
      }
      _answers.add(
        QuizAnswerRecord(
          pairId: question.pair.id,
          prompt: question.promptText,
          selectedAnswer: question.options[index],
          correctAnswer: question.correctAnswer,
          isCorrect: isCorrect,
          explanation: question.explanation,
        ),
      );
    });
  }

  void _advanceQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _answered = false;
        _timedOut = false;
        _showHint = false;
        _lastEarnedPoints = 0;
        _remainingSeconds = _secondsPerQuestion;
      });
      _startQuestionTimer();
      return;
    }

    _questionTimer?.cancel();
    final result = QuizResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      completedAt: DateTime.now(),
      mode: _selectedMode,
      correctCount: _correctCount,
      totalCount: _questions.length,
      categoryFilter: _savedOnly
          ? 'Saved Pairs'
          : _selectedCategory?.label,
      isTimed: _isTimedMode,
      scorePoints: _scorePoints,
      secondsPerQuestion: _isTimedMode ? _secondsPerQuestion : 0,
      answers: List<QuizAnswerRecord>.of(_answers),
    );

    widget.controller.recordQuizResult(result);

    setState(() {
      _lastResult = result;
      _stage = _QuizStage.results;
    });
  }

  Future<void> _confirmExitQuiz() async {
    _questionTimer?.cancel();
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave quiz?'),
        content: const Text(
          'Your current quiz progress will not be saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Going'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (shouldExit == true) {
      setState(() => _stage = _QuizStage.setup);
    } else if (_isTimedMode && !_answered) {
      _startQuestionTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller.quizSessionToken != _lastQuizToken) {
      _syncPresetIfNeeded();
    }
    return SafeArea(
      child: ResponsiveContent(
        maxWidth: 780,
        child: switch (_stage) {
          _QuizStage.setup => _QuizSetupView(
              selectedMode: _selectedMode,
              selectedCategory: _selectedCategory,
              selectedDifficulty: _selectedDifficulty,
              questionCount: _questionCount,
              savedOnly: _savedOnly,
              isTimedMode: _isTimedMode,
              secondsPerQuestion: _secondsPerQuestion,
              savedCount: widget.controller.savedIds.length,
              onModeChanged: (mode) => setState(() => _selectedMode = mode),
              onCategoryChanged: (cat) =>
                  setState(() => _selectedCategory = cat),
              onDifficultyChanged: (diff) =>
                  setState(() => _selectedDifficulty = diff),
              onCountChanged: (count) => setState(() => _questionCount = count),
              onSavedOnlyChanged: (val) => setState(() => _savedOnly = val),
              onTimedModeChanged: (val) => setState(() => _isTimedMode = val),
              onSecondsChanged: (sec) =>
                  setState(() => _secondsPerQuestion = sec),
              onStart: _startQuiz,
              onOpenMatchGame: () => showMatchGameScreen(
                context: context,
                controller: widget.controller,
                initialCategory: _selectedCategory,
                initialDifficulty: _selectedDifficulty,
              ),
              onOpenFillBlanks: () => showFillBlanksScreen(
                context: context,
                controller: widget.controller,
                initialCategory: _selectedCategory,
                initialDifficulty: _selectedDifficulty,
              ),
              onOpenWordScramble: () => showWordScrambleScreen(
                context: context,
                controller: widget.controller,
                initialCategory: _selectedCategory,
                initialDifficulty: _selectedDifficulty,
              ),
            ),
          _QuizStage.active => _ActiveQuizView(
              question: _questions[_currentIndex],
              currentIndex: _currentIndex,
              totalCount: _questions.length,
              correctCount: _correctCount,
              scorePoints: _scorePoints,
              lastEarnedPoints: _lastEarnedPoints,
              currentStreak: _currentStreak,
              selectedOptionIndex: _selectedOptionIndex,
              answered: _answered,
              timedOut: _timedOut,
              isTimedMode: _isTimedMode,
              remainingSeconds: _remainingSeconds,
              totalSeconds: _secondsPerQuestion,
              showHint: _showHint,
              onToggleHint: () => setState(() => _showHint = !_showHint),
              onSelectOption: _selectAnswer,
              onNext: _advanceQuestion,
              onExit: _confirmExitQuiz,
            ),
          _QuizStage.results => QuizResultsView(
              result: _lastResult!,
              bestStreak: _bestStreak,
              controller: widget.controller,
              onRetake: () => _startQuiz(),
              onRetryMistakes: (ids) => _startQuiz(onlyIds: ids),
              onNewQuiz: () => setState(() => _stage = _QuizStage.setup),
            ),
        },
      ),
    );
  }
}

class _QuizSetupView extends StatelessWidget {
  const _QuizSetupView({
    required this.selectedMode,
    required this.selectedCategory,
    required this.selectedDifficulty,
    required this.questionCount,
    required this.savedOnly,
    required this.isTimedMode,
    required this.secondsPerQuestion,
    required this.savedCount,
    required this.onModeChanged,
    required this.onCategoryChanged,
    required this.onDifficultyChanged,
    required this.onCountChanged,
    required this.onSavedOnlyChanged,
    required this.onTimedModeChanged,
    required this.onSecondsChanged,
    required this.onStart,
    required this.onOpenMatchGame,
    required this.onOpenFillBlanks,
    required this.onOpenWordScramble,
  });

  final QuizMode selectedMode;
  final WordCategory? selectedCategory;
  final DifficultyLevel? selectedDifficulty;
  final int questionCount;
  final bool savedOnly;
  final bool isTimedMode;
  final int secondsPerQuestion;
  final int savedCount;
  final ValueChanged<QuizMode> onModeChanged;
  final ValueChanged<WordCategory?> onCategoryChanged;
  final ValueChanged<DifficultyLevel?> onDifficultyChanged;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<bool> onSavedOnlyChanged;
  final ValueChanged<bool> onTimedModeChanged;
  final ValueChanged<int> onSecondsChanged;
  final VoidCallback onStart;
  final VoidCallback onOpenMatchGame;
  final VoidCallback onOpenFillBlanks;
  final VoidCallback onOpenWordScramble;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceLg,
        AppConstants.spaceMd,
        AppConstants.spaceLg,
        AppConstants.space2xl,
      ),
      children: [
        Text(
          'Practice Quiz',
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Check your understanding with instant explanations',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),

        // Drag & Match + Fill in the Blanks interactive activity launchers
        LayoutBuilder(
          builder: (context, constraints) {
            final matchCard = Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[oppor.heroStart, oppor.heroEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onOpenMatchGame,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceMd),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.extension_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Drag & Match Game',
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Connect opposite pairs',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          color: Color(0xFF7CEBC5),
                          size: 26,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );

            final blanksCard = Container(
              decoration: BoxDecoration(
                color: oppor.oppositeContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                border: Border.all(
                  color: oppor.oppositeAccent.withValues(alpha: 0.35),
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onOpenFillBlanks,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceMd),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: oppor.oppositeAccent,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.edit_note_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fill in the Blanks',
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: oppor.onOppositeContainer,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Word bank or type answer',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: oppor.onOppositeContainer
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: oppor.oppositeAccent,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );

            if (constraints.maxWidth >= 560) {
              return Row(
                children: [
                  Expanded(child: matchCard),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(child: blanksCard),
                ],
              );
            }
            return Column(
              children: [
                matchCard,
                const SizedBox(height: AppConstants.spaceSm),
                blanksCard,
              ],
            );
          },
        ),
        const SizedBox(height: AppConstants.spaceSm),
        // Word Scramble Game launcher card
        Container(
          decoration: BoxDecoration(
            color: oppor.successContainer.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(
              color: oppor.success.withValues(alpha: 0.35),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpenWordScramble,
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: oppor.success,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.spellcheck_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Word Scramble Game',
                            style: context.textTheme.titleSmall?.copyWith(
                              color: oppor.success,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Unscramble jumbled letters to reveal the opposite word',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: oppor.success,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),

        // Mode cards
        Text(
          'Choose Quiz Mode',
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 560;
            const spacing = AppConstants.spaceSm;
            final width = twoCols
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final mode in QuizMode.values)
                  SizedBox(
                    width: width,
                    child: _ModeOptionCard(
                      mode: mode,
                      selected: selectedMode == mode,
                      onTap: () => onModeChanged(mode),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppConstants.spaceLg),

        // Saved-only toggle card
        Card(
          child: SwitchListTile(
            value: savedOnly,
            onChanged: savedCount > 0 ? onSavedOnlyChanged : null,
            secondary: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: oppor.wordContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.bookmark_rounded,
                color: oppor.wordAccent,
                size: 20,
              ),
            ),
            title: const Text('Quiz my saved words only'),
            subtitle: Text(
              savedCount > 0
                  ? '$savedCount bookmarked ${savedCount == 1 ? 'pair' : 'pairs'} available'
                  : 'Bookmark pairs from Explore to unlock this mode',
            ),
          ),
        ),

        if (!savedOnly) ...[
          const SizedBox(height: AppConstants.spaceLg),
          Text(
            'Category Focus',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppConstants.spaceXs),
          CategoryChipBar(
            selectedCategory: selectedCategory,
            onSelected: onCategoryChanged,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Text(
            'Difficulty',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppConstants.spaceXs),
          Wrap(
            spacing: AppConstants.spaceXs,
            runSpacing: AppConstants.spaceXs,
            children: [
              ChoiceChip(
                label: const Text('All Levels'),
                selected: selectedDifficulty == null,
                onSelected: (_) => onDifficultyChanged(null),
              ),
              for (final level in DifficultyLevel.values)
                ChoiceChip(
                  label: Text(level.label),
                  selected: selectedDifficulty == level,
                  onSelected: (_) => onDifficultyChanged(level),
                ),
            ],
          ),
        ],

        const SizedBox(height: AppConstants.spaceLg),

        // Timed Quiz Mode Card with Countdown Selector
        Card(
          color: isTimedMode
              ? oppor.wordContainer.withValues(alpha: 0.55)
              : Theme.of(context).cardTheme.color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            side: BorderSide(
              color: isTimedMode ? oppor.wordAccent : oppor.cardBorder,
              width: isTimedMode ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              children: [
                SwitchListTile(
                  value: isTimedMode,
                  onChanged: onTimedModeChanged,
                  secondary: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isTimedMode
                          ? oppor.wordAccent
                          : oppor.wordContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.timer_outlined,
                      color: isTimedMode ? Colors.white : oppor.wordAccent,
                      size: 21,
                    ),
                  ),
                  title: const Text('Timed Quiz Challenge'),
                  subtitle: Text(
                    isTimedMode
                        ? '$secondsPerQuestion sec per question • Speed & streak bonus points'
                        : 'Add a live countdown timer & points scoring',
                  ),
                ),
                if (isTimedMode)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spaceMd,
                      0,
                      AppConstants.spaceMd,
                      AppConstants.spaceSm,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment<int>(value: 10, label: Text('10s Fast')),
                          ButtonSegment<int>(value: 15, label: Text('15s Normal')),
                          ButtonSegment<int>(value: 20, label: Text('20s Relaxed')),
                        ],
                        selected: <int>{secondsPerQuestion},
                        onSelectionChanged: (set) => onSecondsChanged(set.first),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),

        Text(
          'Quiz Length',
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppConstants.spaceXs),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment<int>(value: 5, label: Text('5 Qs')),
            ButtonSegment<int>(value: 10, label: Text('10 Qs')),
            ButtonSegment<int>(value: 15, label: Text('15 Qs')),
          ],
          selected: <int>{questionCount},
          onSelectionChanged: (set) => onCountChanged(set.first),
        ),
        const SizedBox(height: AppConstants.spaceXl),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onStart,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 54),
            ),
            icon: Icon(
              isTimedMode ? Icons.timer_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(isTimedMode ? 'Start Timed Quiz' : 'Start Quiz'),
          ),
        ),
      ],
    );
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final QuizMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: selected
          ? oppor.wordContainer.withValues(alpha: 0.72)
          : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        side: BorderSide(
          color: selected ? oppor.wordAccent : oppor.cardBorder,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected
                      ? oppor.wordAccent
                      : oppor.wordContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  mode.icon,
                  size: 21,
                  color: selected ? Colors.white : oppor.wordAccent,
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.label,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mode.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveQuizView extends StatelessWidget {
  const _ActiveQuizView({
    required this.question,
    required this.currentIndex,
    required this.totalCount,
    required this.correctCount,
    required this.scorePoints,
    required this.lastEarnedPoints,
    required this.currentStreak,
    required this.selectedOptionIndex,
    required this.answered,
    required this.timedOut,
    required this.isTimedMode,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.showHint,
    required this.onToggleHint,
    required this.onSelectOption,
    required this.onNext,
    required this.onExit,
  });

  final QuizQuestion question;
  final int currentIndex;
  final int totalCount;
  final int correctCount;
  final int scorePoints;
  final int lastEarnedPoints;
  final int currentStreak;
  final int? selectedOptionIndex;
  final bool answered;
  final bool timedOut;
  final bool isTimedMode;
  final int remainingSeconds;
  final int totalSeconds;
  final bool showHint;
  final VoidCallback onToggleHint;
  final ValueChanged<int> onSelectOption;
  final VoidCallback onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final progress = (currentIndex + (answered ? 1 : 0)) / totalCount;
    final isLast = currentIndex + 1 == totalCount;
    final isCorrectSelection =
        answered && !timedOut && selectedOptionIndex == question.correctIndex;

    final timeRatio =
        totalSeconds <= 0 ? 0.0 : (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
    final timerColor = remainingSeconds <= 3
        ? oppor.danger
        : remainingSeconds <= 6
            ? oppor.warning
            : oppor.wordAccent;
    final timerBg = remainingSeconds <= 3
        ? oppor.dangerContainer
        : remainingSeconds <= 6
            ? oppor.warningContainer
            : oppor.wordContainer;

    return Column(
      children: [
        // Quiz top bar
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceSm,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.spaceXs,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Exit quiz',
                onPressed: onExit,
                icon: const Icon(Icons.close_rounded),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Question ${currentIndex + 1} of $totalCount',
                          style: context.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (currentStreak >= 2) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: oppor.oppositeContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 13,
                                  color: oppor.oppositeAccent,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${currentStreak}x',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: oppor.oppositeAccent,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor: oppor.wordContainer,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(oppor.wordAccent),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              if (isTimedMode) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: timerBg,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_rounded,
                        size: 15,
                        color: timerColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${remainingSeconds}s',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: timerColor,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: oppor.successContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isTimedMode
                          ? Icons.bolt_rounded
                          : Icons.check_circle_rounded,
                      size: 16,
                      color: oppor.success,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      isTimedMode ? '$scorePoints' : '$correctCount',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: oppor.success,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isTimedMode)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spaceLg,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusPill),
              child: LinearProgressIndicator(
                value: timeRatio,
                minHeight: 4,
                backgroundColor: timerBg,
                valueColor: AlwaysStoppedAnimation<Color>(timerColor),
              ),
            ),
          ),

        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: ListView(
              key: ValueKey<String>(question.id),
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                AppConstants.spaceMd,
                AppConstants.spaceLg,
                AppConstants.spaceLg,
              ),
              children: [
                // Question prompt card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: oppor.wordContainer,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Text(
                                question.promptLabel.toUpperCase(),
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.wordAccent,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            const Spacer(),
                            DifficultyBadge(
                              level: question.pair.difficulty,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        Text(
                          question.promptText,
                          style: (question.kind == QuestionKind.fillInBlank
                                  ? context.textTheme.titleLarge
                                  : context.textTheme.displaySmall)
                              ?.copyWith(
                            fontWeight: FontWeight.w900,
                            height: 1.3,
                          ),
                        ),
                        if (question.kind == QuestionKind.multipleChoice) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${question.pair.wordPhonetic}  •  ${question.pair.category.label}  •  ${question.pair.partOfSpeech.abbreviation}',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (question.helperHint != null) ...[
                          const SizedBox(height: AppConstants.spaceSm),
                          if (showHint || answered)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(
                                AppConstants.spaceSm,
                              ),
                              decoration: BoxDecoration(
                                color: oppor.wordContainer
                                    .withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusSm,
                                ),
                              ),
                              child: Text(
                                question.helperHint!,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSurface,
                                ),
                              ),
                            )
                          else
                            TextButton.icon(
                              onPressed: onToggleHint,
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(
                                Icons.lightbulb_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Show meaning hint'),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),

                // Answer options — dedicated bold True/False buttons OR 4-option A-D tiles
                if (question.kind == QuestionKind.trueFalse)
                  Row(
                    children: [
                      Expanded(
                        child: _TrueFalseButton(
                          label: 'TRUE',
                          subtitle: 'They are opposites',
                          icon: Icons.check_rounded,
                          accentColor: oppor.success,
                          containerColor: oppor.successContainer,
                          isAnswered: answered,
                          isSelected: selectedOptionIndex == 0,
                          isCorrect: question.correctIndex == 0,
                          onTap: () => onSelectOption(0),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: _TrueFalseButton(
                          label: 'FALSE',
                          subtitle: 'Not opposites',
                          icon: Icons.close_rounded,
                          accentColor: oppor.danger,
                          containerColor: oppor.dangerContainer,
                          isAnswered: answered,
                          isSelected: selectedOptionIndex == 1,
                          isCorrect: question.correctIndex == 1,
                          onTap: () => onSelectOption(1),
                        ),
                      ),
                    ],
                  )
                else
                  for (var i = 0; i < question.options.length; i++) ...[
                    _OptionTile(
                      label: question.options[i],
                      letter: String.fromCharCode(65 + i),
                      isAnswered: answered,
                      isSelected: selectedOptionIndex == i,
                      isCorrect: i == question.correctIndex,
                      onTap: () => onSelectOption(i),
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                  ],

                if (question.kind == QuestionKind.trueFalse)
                  const SizedBox(height: AppConstants.spaceSm),

                // Instant feedback & explanation banner
                if (answered)
                  AnimatedContainer(
                    duration: AppConstants.fastDuration,
                    margin: const EdgeInsets.only(top: AppConstants.spaceXs),
                    padding: const EdgeInsets.all(AppConstants.spaceMd),
                    decoration: BoxDecoration(
                      color: isCorrectSelection
                          ? oppor.successContainer
                          : oppor.dangerContainer,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusLg),
                      border: Border.all(
                        color:
                            (isCorrectSelection ? oppor.success : oppor.danger)
                                .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCorrectSelection
                              ? Icons.check_circle_rounded
                              : timedOut
                                  ? Icons.timer_off_rounded
                                  : Icons.info_rounded,
                          color: isCorrectSelection
                              ? oppor.success
                              : oppor.danger,
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isCorrectSelection
                                    ? isTimedMode
                                        ? 'Correct! +$lastEarnedPoints pts${currentStreak >= 2 ? ' (${currentStreak}x streak!)' : ''}'
                                        : currentStreak >= 2
                                            ? 'Correct! $currentStreak in a row!'
                                            : 'Correct!'
                                    : timedOut
                                        ? "Time's up!"
                                        : 'Not quite — good try!',
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: isCorrectSelection
                                      ? oppor.success
                                      : oppor.danger,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${question.pair.word} ${question.pair.wordPhonetic} ↔ '
                                '${question.pair.opposite} ${question.pair.oppositePhonetic}',
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: context.colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                question.explanation,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: context.colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Next button footer
        if (answered)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceLg,
              AppConstants.spaceXs,
              AppConstants.spaceLg,
              AppConstants.spaceMd,
            ),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onNext,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 52),
                ),
                icon: Icon(
                  isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
                ),
                label: Text(isLast ? 'See Results' : 'Next Question'),
              ),
            ),
          ),
      ],
    );
  }
}

class _TrueFalseButton extends StatelessWidget {
  const _TrueFalseButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.containerColor,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color containerColor;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    Color bg = containerColor.withValues(alpha: 0.45);
    Color border = accentColor.withValues(alpha: 0.38);
    Color fg = accentColor;

    if (isAnswered) {
      if (isCorrect) {
        bg = oppor.success;
        border = oppor.success;
        fg = Colors.white;
      } else if (isSelected && !isCorrect) {
        bg = oppor.danger;
        border = oppor.danger;
        fg = Colors.white;
      } else {
        bg = Theme.of(context).cardTheme.color ?? context.colors.surface;
        border = oppor.cardBorder;
        fg = context.colors.onSurfaceVariant;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      child: InkWell(
        onTap: isAnswered ? null : onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: AnimatedContainer(
          duration: AppConstants.fastDuration,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceMd,
            vertical: 22,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(
              color: border,
              width: (isAnswered && (isCorrect || isSelected)) ? 2.2 : 1.5,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAnswered && (isCorrect || isSelected)
                      ? Colors.white.withValues(alpha: 0.22)
                      : accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAnswered && isCorrect
                      ? Icons.check_circle_rounded
                      : icon,
                  color: fg,
                  size: 26,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: context.textTheme.titleMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: context.textTheme.labelSmall?.copyWith(
                  color: isAnswered && (isCorrect || isSelected)
                      ? Colors.white.withValues(alpha: 0.88)
                      : context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.letter,
    required this.isAnswered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final String letter;
  final bool isAnswered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    Color bg = Theme.of(context).cardTheme.color ?? context.colors.surface;
    Color border = oppor.cardBorder;
    Color badgeBg = oppor.wordContainer;
    Color badgeFg = oppor.wordAccent;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isAnswered) {
      if (isCorrect) {
        bg = oppor.successContainer.withValues(alpha: 0.72);
        border = oppor.success;
        badgeBg = oppor.success;
        badgeFg = Colors.white;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = oppor.success;
      } else if (isSelected && !isCorrect) {
        bg = oppor.dangerContainer.withValues(alpha: 0.72);
        border = oppor.danger;
        badgeBg = oppor.danger;
        badgeFg = Colors.white;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = oppor.danger;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: isAnswered ? null : onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceMd,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(
              color: border,
              width: (isAnswered && (isCorrect || isSelected)) ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: badgeFg,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, color: trailingColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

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
import '../widgets/progress_ring.dart';
import 'fill_blanks_screen.dart';
import 'match_game_screen.dart';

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

  // Active quiz state
  int _lastQuizToken = -1;
  List<QuizQuestion> _questions = const <QuizQuestion>[];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _answered = false;
  bool _showHint = false;
  int _correctCount = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  final List<QuizAnswerRecord> _answers = <QuizAnswerRecord>[];
  QuizResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _syncPresetIfNeeded();
  }

  void _syncPresetIfNeeded() {
    final token = widget.controller.quizSessionToken;
    if (token == _lastQuizToken) return;
    _lastQuizToken = token;
    if (token > 0) {
      _selectedDifficulty = widget.controller.quizPresetDifficulty;
      _savedOnly = false;
      _stage = _QuizStage.setup;
    }
  }

  void _startQuiz() {
    final generated = widget.controller.createQuiz(
      mode: _selectedMode,
      questionCount: _questionCount,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      savedOnly: _savedOnly,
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
      _showHint = false;
      _correctCount = 0;
      _currentStreak = 0;
      _bestStreak = 0;
      _answers.clear();
      _lastResult = null;
      _stage = _QuizStage.active;
    });
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    final question = _questions[_currentIndex];
    final isCorrect = question.isCorrectChoice(index);

    setState(() {
      _selectedOptionIndex = index;
      _answered = true;
      if (isCorrect) {
        _correctCount++;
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
        _showHint = false;
      });
      return;
    }

    final result = QuizResult(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      completedAt: DateTime.now(),
      mode: _selectedMode,
      correctCount: _correctCount,
      totalCount: _questions.length,
      categoryFilter: _savedOnly
          ? 'Saved Pairs'
          : _selectedCategory?.label,
      answers: List<QuizAnswerRecord>.of(_answers),
    );

    widget.controller.recordQuizResult(result);

    setState(() {
      _lastResult = result;
      _stage = _QuizStage.results;
    });
  }

  Future<void> _confirmExitQuiz() async {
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

    if (shouldExit == true && mounted) {
      setState(() => _stage = _QuizStage.setup);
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
              savedCount: widget.controller.savedIds.length,
              onModeChanged: (mode) => setState(() => _selectedMode = mode),
              onCategoryChanged: (cat) =>
                  setState(() => _selectedCategory = cat),
              onDifficultyChanged: (diff) =>
                  setState(() => _selectedDifficulty = diff),
              onCountChanged: (count) => setState(() => _questionCount = count),
              onSavedOnlyChanged: (val) => setState(() => _savedOnly = val),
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
            ),
          _QuizStage.active => _ActiveQuizView(
              question: _questions[_currentIndex],
              currentIndex: _currentIndex,
              totalCount: _questions.length,
              correctCount: _correctCount,
              currentStreak: _currentStreak,
              selectedOptionIndex: _selectedOptionIndex,
              answered: _answered,
              showHint: _showHint,
              onToggleHint: () => setState(() => _showHint = !_showHint),
              onSelectOption: _selectAnswer,
              onNext: _advanceQuestion,
              onExit: _confirmExitQuiz,
            ),
          _QuizStage.results => _QuizResultsView(
              result: _lastResult!,
              bestStreak: _bestStreak,
              controller: widget.controller,
              onRetake: _startQuiz,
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
    required this.savedCount,
    required this.onModeChanged,
    required this.onCategoryChanged,
    required this.onDifficultyChanged,
    required this.onCountChanged,
    required this.onSavedOnlyChanged,
    required this.onStart,
    required this.onOpenMatchGame,
    required this.onOpenFillBlanks,
  });

  final QuizMode selectedMode;
  final WordCategory? selectedCategory;
  final DifficultyLevel? selectedDifficulty;
  final int questionCount;
  final bool savedOnly;
  final int savedCount;
  final ValueChanged<QuizMode> onModeChanged;
  final ValueChanged<WordCategory?> onCategoryChanged;
  final ValueChanged<DifficultyLevel?> onDifficultyChanged;
  final ValueChanged<int> onCountChanged;
  final ValueChanged<bool> onSavedOnlyChanged;
  final VoidCallback onStart;
  final VoidCallback onOpenMatchGame;
  final VoidCallback onOpenFillBlanks;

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
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Quiz'),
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
    required this.currentStreak,
    required this.selectedOptionIndex,
    required this.answered,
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
  final int currentStreak;
  final int? selectedOptionIndex;
  final bool answered;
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
        answered && selectedOptionIndex == question.correctIndex;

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
              const SizedBox(width: AppConstants.spaceMd),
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
                      Icons.check_circle_rounded,
                      size: 16,
                      color: oppor.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$correctCount',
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

                // Answer options (A, B, C, D for 4-option MCQs)
                for (var i = 0; i < question.options.length; i++) ...[
                  _OptionTile(
                    label: question.options[i],
                    letter: question.kind == QuestionKind.trueFalse
                        ? (i == 0 ? 'T' : 'F')
                        : String.fromCharCode(65 + i),
                    isAnswered: answered,
                    isSelected: selectedOptionIndex == i,
                    isCorrect: i == question.correctIndex,
                    onTap: () => onSelectOption(i),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                ],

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
                                    ? currentStreak >= 2
                                        ? 'Correct! ${currentStreak} in a row!'
                                        : 'Correct!'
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

class _QuizResultsView extends StatelessWidget {
  const _QuizResultsView({
    required this.result,
    required this.bestStreak,
    required this.controller,
    required this.onRetake,
    required this.onNewQuiz,
  });

  final QuizResult result;
  final int bestStreak;
  final OpporController controller;
  final VoidCallback onRetake;
  final VoidCallback onNewQuiz;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final accent = result.percentage >= 75
        ? oppor.success
        : result.percentage >= 50
            ? oppor.warning
            : oppor.oppositeAccent;
    final accentBg = result.percentage >= 75
        ? oppor.successContainer
        : result.percentage >= 50
            ? oppor.warningContainer
            : oppor.oppositeContainer;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceLg,
        AppConstants.spaceLg,
        AppConstants.spaceLg,
        AppConstants.space2xl,
      ),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceXl),
            child: Column(
              children: [
                ProgressRing(
                  progress: result.accuracy,
                  size: 120,
                  strokeWidth: 11,
                  activeColor: accent,
                  trackColor: accentBg,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${result.percentage}%',
                        style: context.textTheme.headlineMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w900,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        '${result.correctCount}/${result.totalCount}',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  result.gradeLabel,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.mode.label}  •  ${result.categoryFilter ?? 'All categories'}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.successContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${result.correctCount}',
                              style: context.textTheme.titleLarge?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Correct',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.dangerContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${result.totalCount - result.correctCount}',
                              style: context.textTheme.titleLarge?.copyWith(
                                color: oppor.danger,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Missed',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.danger,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.oppositeContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${bestStreak}x',
                              style: context.textTheme.titleLarge?.copyWith(
                                color: oppor.oppositeAccent,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Best Streak',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.oppositeAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Wrap(
                  spacing: AppConstants.spaceSm,
                  runSpacing: AppConstants.spaceXs,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: onRetake,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Retake Quiz'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onNewQuiz,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Change Settings'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),
        Text(
          'Answer Review',
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        for (final record in result.answers) ...[
          Builder(
            builder: (context) {
              final saved = controller.isSaved(record.pairId);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceMd),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        record.isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: record.isCorrect ? oppor.success : oppor.danger,
                        size: 22,
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.prompt,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (!record.isCorrect)
                              Text(
                                'Your answer: ${record.selectedAnswer}',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: oppor.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            Text(
                              'Correct: ${record.correctAnswer}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              record.explanation,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: saved ? 'Remove bookmark' : 'Save to revisit',
                        onPressed: () => controller.toggleSaved(record.pairId),
                        icon: Icon(
                          saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: saved
                              ? oppor.wordAccent
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppConstants.spaceSm),
        ],
      ],
    );
  }
}

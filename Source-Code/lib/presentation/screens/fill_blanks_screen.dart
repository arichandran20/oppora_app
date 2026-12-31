import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/progress_ring.dart';

Future<void> showFillBlanksScreen({
  required BuildContext context,
  required OpporController controller,
  WordCategory? initialCategory,
  DifficultyLevel? initialDifficulty,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => FillBlanksScreen(
        controller: controller,
        initialCategory: initialCategory,
        initialDifficulty: initialDifficulty,
      ),
    ),
  );
}

enum _InputStyle { wordBank, typeAnswer }

class _BlankPrompt {
  const _BlankPrompt({
    required this.pair,
    required this.maskedSentence,
    required this.answer,
    required this.options,
  });

  final OppositePair pair;
  final String maskedSentence;
  final String answer;
  final List<String> options;
}

/// Interactive Fill-in-the-Blanks practice activity supporting both a
/// tappable **Word Bank** and free-text **Type Answer** recall mode.
class FillBlanksScreen extends StatefulWidget {
  const FillBlanksScreen({
    super.key,
    required this.controller,
    this.initialCategory,
    this.initialDifficulty,
  });

  final OpporController controller;
  final WordCategory? initialCategory;
  final DifficultyLevel? initialDifficulty;

  @override
  State<FillBlanksScreen> createState() => _FillBlanksScreenState();
}

class _FillBlanksScreenState extends State<FillBlanksScreen> {
  final Random _random = Random();
  final TextEditingController _textController = TextEditingController();

  WordCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  _InputStyle _inputStyle = _InputStyle.wordBank;
  final int _roundSize = 8;

  List<_BlankPrompt> _prompts = const <_BlankPrompt>[];
  List<OppositePair> _missedPairs = <OppositePair>[];

  int _currentIndex = 0;
  bool _answered = false;
  bool _wasCorrect = false;
  bool _showMeaningHint = false;
  bool _showLetterHint = false;
  String? _submittedAnswer;

  int _correctCount = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _selectedDifficulty = widget.initialDifficulty;
    _buildSession();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _buildSession({List<OppositePair>? customPairs}) {
    final all = widget.controller.allPairs;
    List<OppositePair> pool;

    if (customPairs != null && customPairs.isNotEmpty) {
      pool = List<OppositePair>.of(customPairs);
    } else {
      pool = all.where((pair) {
        if (_selectedCategory != null && pair.category != _selectedCategory) {
          return false;
        }
        if (_selectedDifficulty != null &&
            pair.difficulty != _selectedDifficulty) {
          return false;
        }
        return true;
      }).toList();
      if (pool.isEmpty) pool = List<OppositePair>.of(all);
    }

    pool.shuffle(_random);
    final selected = pool.take(_roundSize.clamp(1, pool.length)).toList();

    final generated = selected.map((rawPair) {
      final pair = _random.nextBool() ? rawPair.swapped() : rawPair;
      final masked = maskWordInSentence(
        sentence: pair.oppositeExample,
        target: pair.opposite,
        placeholder: '________',
      );
      final distractors = _buildWordBank(pair, all);
      return _BlankPrompt(
        pair: pair,
        maskedSentence: masked,
        answer: pair.opposite,
        options: distractors,
      );
    }).toList();

    _textController.clear();
    setState(() {
      _prompts = generated;
      _missedPairs = <OppositePair>[];
      _currentIndex = 0;
      _answered = false;
      _wasCorrect = false;
      _showMeaningHint = false;
      _showLetterHint = false;
      _submittedAnswer = null;
      _correctCount = 0;
      _currentStreak = 0;
      _bestStreak = 0;
      _completed = false;
    });
  }

  List<String> _buildWordBank(OppositePair target, List<OppositePair> all) {
    final seen = <String>{target.opposite.toLowerCase()};
    final candidates = <String>[];

    // Include the clue word itself so learners really distinguish opposites!
    if (!seen.contains(target.word.toLowerCase())) {
      candidates.add(target.word);
      seen.add(target.word.toLowerCase());
    }

    final samePos = List<OppositePair>.of(
      all.where((p) => p.id != target.id && p.partOfSpeech == target.partOfSpeech),
    )..shuffle(_random);
    final others = List<OppositePair>.of(
      all.where((p) => p.id != target.id && p.partOfSpeech != target.partOfSpeech),
    )..shuffle(_random);

    for (final item in <OppositePair>[...samePos, ...others]) {
      if (candidates.length >= 3) break;
      for (final word in <String>[item.opposite, item.word]) {
        if (candidates.length >= 3) break;
        final lower = word.toLowerCase();
        if (!seen.contains(lower)) {
          candidates.add(word);
          seen.add(lower);
        }
      }
    }

    final bank = <String>[target.opposite, ...candidates]..shuffle(_random);
    return bank;
  }

  void _checkAnswer(String rawInput) {
    if (_answered || _prompts.isEmpty) return;
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return;

    final prompt = _prompts[_currentIndex];
    final correct = trimmed.toLowerCase() == prompt.answer.toLowerCase();
    widget.controller.recordWordStudied(
      prompt.pair.id,
      source: StudySource.fillBlanks,
    );

    FocusScope.of(context).unfocus();
    setState(() {
      _answered = true;
      _wasCorrect = correct;
      _submittedAnswer = trimmed;
      if (correct) {
        _correctCount++;
        _currentStreak++;
        if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
      } else {
        _currentStreak = 0;
        if (!_missedPairs.any((p) => p.id == prompt.pair.id)) {
          _missedPairs.add(prompt.pair);
        }
      }
    });
  }

  void _nextPrompt() {
    if (_currentIndex + 1 < _prompts.length) {
      _textController.clear();
      setState(() {
        _currentIndex++;
        _answered = false;
        _wasCorrect = false;
        _showMeaningHint = false;
        _showLetterHint = false;
        _submittedAnswer = null;
      });
      return;
    }

    widget.controller.recordStudyActivity(
      count: _correctCount.clamp(1, 8),
    );
    setState(() => _completed = true);
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final hasPrompts = _prompts.isNotEmpty;
    final progress = hasPrompts
        ? (_completed
            ? 1.0
            : (_currentIndex + (_answered ? 1 : 0)) / _prompts.length)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fill in the Blanks'),
        actions: [
          IconButton(
            tooltip: 'New round',
            onPressed: () => _buildSession(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 780,
          child: _completed
              ? _BlanksSummaryView(
                  total: _prompts.length,
                  correct: _correctCount,
                  bestStreak: _bestStreak,
                  missedPairs: _missedPairs,
                  controller: widget.controller,
                  onRetryMissed: () => _buildSession(customPairs: _missedPairs),
                  onNewRound: () => _buildSession(),
                  onDone: () => Navigator.of(context).pop(),
                )
              : Column(
                  children: [
                    // Progress header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                      ),
                      child: Row(
                        children: [
                          Text(
                            hasPrompts
                                ? 'Blank ${_currentIndex + 1} of ${_prompts.length}'
                                : 'No prompts',
                            style: context.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (_currentStreak >= 2) ...[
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
                                    '${_currentStreak}x',
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                      color: oppor.oppositeAccent,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: oppor.successContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              'Score: $_correctCount',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceLg,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: oppor.wordContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            oppor.wordAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXs),

                    // Mode toggle (Word Bank vs Type Answer)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceLg,
                      ),
                      child: SegmentedButton<_InputStyle>(
                        segments: const [
                          ButtonSegment<_InputStyle>(
                            value: _InputStyle.wordBank,
                            icon: Icon(Icons.touch_app_outlined, size: 17),
                            label: Text('Word Bank'),
                          ),
                          ButtonSegment<_InputStyle>(
                            value: _InputStyle.typeAnswer,
                            icon: Icon(Icons.keyboard_outlined, size: 17),
                            label: Text('Type Answer'),
                          ),
                        ],
                        selected: <_InputStyle>{_inputStyle},
                        onSelectionChanged: (set) {
                          setState(() {
                            _inputStyle = set.first;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXs),

                    // Category & Difficulty filters
                    CategoryChipBar(
                      selectedCategory: _selectedCategory,
                      onSelected: (cat) {
                        _selectedCategory = cat;
                        _buildSession();
                      },
                    ),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spaceLg,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: const Text('All Levels'),
                              visualDensity: VisualDensity.compact,
                              selected: _selectedDifficulty == null,
                              onSelected: (_) {
                                _selectedDifficulty = null;
                                _buildSession();
                              },
                            ),
                          ),
                          for (final level in DifficultyLevel.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(level.label),
                                visualDensity: VisualDensity.compact,
                                selected: _selectedDifficulty == level,
                                onSelected: (selected) {
                                  _selectedDifficulty =
                                      selected ? level : null;
                                  _buildSession();
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Main activity body
                    Expanded(
                      child: hasPrompts
                          ? _buildPromptBody(_prompts[_currentIndex], oppor)
                          : const Center(
                              child: Text('No word pairs available.'),
                            ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildPromptBody(_BlankPrompt prompt, OpporColors oppor) {
    final pair = prompt.pair;
    final filledSentence = _answered
        ? prompt.maskedSentence.replaceFirst('________', prompt.answer)
        : prompt.maskedSentence;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSaved = widget.controller.isSaved(pair.id);

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // Sentence prompt card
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
                            'OPPOSITE OF "${pair.word.toUpperCase()}"',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        DifficultyBadge(level: pair.difficulty, compact: true),
                        const Spacer(),
                        IconButton(
                          tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              widget.controller.toggleSaved(pair.id),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: isSaved
                                ? oppor.wordAccent
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),

                    // Highlighted sentence with live filled blank
                    _SentenceWithBlank(
                      sentence: filledSentence,
                      blankWord: _answered ? prompt.answer : '________',
                      accentColor: _answered
                          ? (_wasCorrect ? oppor.success : oppor.oppositeAccent)
                          : oppor.wordAccent,
                      containerColor: _answered
                          ? (_wasCorrect
                              ? oppor.successContainer
                              : oppor.oppositeContainer)
                          : oppor.wordContainer,
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Clue: ${pair.word} ${pair.wordPhonetic} (${pair.partOfSpeech.abbreviation}) — ${pair.wordDefinition}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),

                    if (!_answered) ...[
                      const SizedBox(height: AppConstants.spaceSm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(
                              () => _showMeaningHint = !_showMeaningHint,
                            ),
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
                            label: Text(
                              _showMeaningHint ? 'Hide meaning' : 'Meaning hint',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(
                              () => _showLetterHint = !_showLetterHint,
                            ),
                            style: TextButton.styleFrom(
                              minimumSize: Size.zero,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.abc_rounded, size: 18),
                            label: Text(
                              _showLetterHint ? 'Hide letters' : 'Letter hint',
                            ),
                          ),
                        ],
                      ),
                      if (_showMeaningHint || _showLetterHint) ...[
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          decoration: BoxDecoration(
                            color: oppor.warningContainer.withValues(alpha: 0.5),
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusSm),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_showMeaningHint)
                                Text(
                                  'Meaning: ${pair.oppositeDefinition}',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context.colors.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              if (_showLetterHint)
                                Text(
                                  'Starts with "${prompt.answer[0].toUpperCase()}"  •  ${prompt.answer.length} letters',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: oppor.warning,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // Input area: Word Bank OR Type Answer
            if (_inputStyle == _InputStyle.wordBank) ...[
              Text(
                'Choose the word that fits best:',
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoCols = constraints.maxWidth >= 420;
                  const spacing = AppConstants.spaceSm;
                  final width = twoCols
                      ? (constraints.maxWidth - spacing) / 2
                      : constraints.maxWidth;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final option in prompt.options)
                        SizedBox(
                          width: width,
                          child: _WordBankChipButton(
                            word: option,
                            answered: _answered,
                            isCorrect: option.toLowerCase() ==
                                prompt.answer.toLowerCase(),
                            isSelected: _submittedAnswer?.toLowerCase() ==
                                option.toLowerCase(),
                            onTap: () => _checkAnswer(option),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ] else ...[
              TextField(
                controller: _textController,
                enabled: !_answered,
                textInputAction: TextInputAction.done,
                onSubmitted: _checkAnswer,
                decoration: const InputDecoration(
                  labelText: 'Type the missing opposite word',
                  hintText: 'Enter your answer...',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              if (!_answered) ...[
                const SizedBox(height: AppConstants.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _checkAnswer(_textController.text),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 19),
                        label: const Text('Check Answer'),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    OutlinedButton(
                      onPressed: () => _checkAnswer('(skipped)'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                      child: const Text('Reveal'),
                    ),
                  ],
                ),
              ],
            ],

            // Feedback banner + Next button
            if (_answered) ...[
              const SizedBox(height: AppConstants.spaceMd),
              Container(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                decoration: BoxDecoration(
                  color: _wasCorrect
                      ? oppor.successContainer
                      : oppor.dangerContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  border: Border.all(
                    color: (_wasCorrect ? oppor.success : oppor.danger)
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _wasCorrect
                              ? Icons.check_circle_rounded
                              : Icons.info_rounded,
                          color: _wasCorrect ? oppor.success : oppor.danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _wasCorrect
                                ? 'Great job! Exact match.'
                                : 'Answer: "${prompt.answer}"',
                            style: context.textTheme.titleSmall?.copyWith(
                              color:
                                  _wasCorrect ? oppor.success : oppor.danger,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${prompt.answer} ${pair.oppositePhonetic}: ${pair.oppositeDefinition}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pair.usageTip,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _nextPrompt,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  icon: Icon(
                    _currentIndex + 1 == _prompts.length
                        ? Icons.flag_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    _currentIndex + 1 == _prompts.length
                        ? 'See Summary'
                        : 'Next Sentence',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SentenceWithBlank extends StatelessWidget {
  const _SentenceWithBlank({
    required this.sentence,
    required this.blankWord,
    required this.accentColor,
    required this.containerColor,
  });

  final String sentence;
  final String blankWord;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final baseStyle = context.textTheme.titleLarge?.copyWith(
          color: context.colors.onSurface,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ) ??
        const TextStyle();

    final idx = sentence.indexOf(blankWord);
    if (idx < 0) {
      return Text(sentence, style: baseStyle);
    }

    final before = sentence.substring(0, idx);
    final after = sentence.substring(idx + blankWord.length);

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: before),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.6),
                  width: 1.4,
                ),
              ),
              child: Text(
                blankWord,
                style: baseStyle.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

class _WordBankChipButton extends StatelessWidget {
  const _WordBankChipButton({
    required this.word,
    required this.answered,
    required this.isCorrect,
    required this.isSelected,
    required this.onTap,
  });

  final String word;
  final bool answered;
  final bool isCorrect;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    Color bg = Theme.of(context).cardTheme.color ?? context.colors.surface;
    Color border = oppor.cardBorder;
    Color fg = context.colors.onSurface;
    IconData? icon;

    if (answered) {
      if (isCorrect) {
        bg = oppor.successContainer;
        border = oppor.success;
        fg = oppor.success;
        icon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bg = oppor.dangerContainer;
        border = oppor.danger;
        fg = oppor.danger;
        icon = Icons.cancel_rounded;
      }
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: answered ? null : onTap,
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
              width: (answered && (isCorrect || isSelected)) ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 6),
                Icon(icon, color: fg, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BlanksSummaryView extends StatelessWidget {
  const _BlanksSummaryView({
    required this.total,
    required this.correct,
    required this.bestStreak,
    required this.missedPairs,
    required this.controller,
    required this.onRetryMissed,
    required this.onNewRound,
    required this.onDone,
  });

  final int total;
  final int correct;
  final int bestStreak;
  final List<OppositePair> missedPairs;
  final OpporController controller;
  final VoidCallback onRetryMissed;
  final VoidCallback onNewRound;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final ratio = total == 0 ? 0.0 : correct / total;
    final pct = (ratio * 100).round();

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spaceLg),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceXl),
            child: Column(
              children: [
                ProgressRing(
                  progress: ratio,
                  size: 116,
                  strokeWidth: 10,
                  activeColor: pct >= 70 ? oppor.success : oppor.warning,
                  trackColor: pct >= 70
                      ? oppor.successContainer
                      : oppor.warningContainer,
                  child: Text(
                    '$pct%',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: pct >= 70 ? oppor.success : oppor.warning,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  pct >= 80 ? 'Sharp Context Skills!' : 'Practice Complete!',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You filled $correct of $total blanks correctly.',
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
                              '$correct',
                              style: context.textTheme.titleMedium?.copyWith(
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
                    const SizedBox(width: 8),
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
                              '${total - correct}',
                              style: context.textTheme.titleMedium?.copyWith(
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
                    const SizedBox(width: 8),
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
                              style: context.textTheme.titleMedium?.copyWith(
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
                if (missedPairs.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onRetryMissed,
                      style: FilledButton.styleFrom(
                        backgroundColor: oppor.warning,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: Text(
                        'Retry ${missedPairs.length} Missed ${missedPairs.length == 1 ? 'Blank' : 'Blanks'}',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onNewRound,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('New Round'),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDone,
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

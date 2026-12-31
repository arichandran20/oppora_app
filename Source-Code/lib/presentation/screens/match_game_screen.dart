import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/progress_ring.dart';

Future<void> showMatchGameScreen({
  required BuildContext context,
  required OpporController controller,
  WordCategory? initialCategory,
  DifficultyLevel? initialDifficulty,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => MatchGameScreen(
        controller: controller,
        initialCategory: initialCategory,
        initialDifficulty: initialDifficulty,
      ),
    ),
  );
}

enum _MatchStage { playing, completed }

/// Interactive Drag-and-Match game where learners connect English words with
/// their opposites using either drag-and-drop or tap-to-match gestures.
class MatchGameScreen extends StatefulWidget {
  const MatchGameScreen({
    super.key,
    required this.controller,
    this.initialCategory,
    this.initialDifficulty,
  });

  final OpporController controller;
  final WordCategory? initialCategory;
  final DifficultyLevel? initialDifficulty;

  @override
  State<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchGameScreenState extends State<MatchGameScreen> {
  final Random _random = Random();

  WordCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  int _roundSize = 6;

  _MatchStage _stage = _MatchStage.playing;
  List<OppositePair> _leftItems = const <OppositePair>[];
  List<OppositePair> _rightItems = const <OppositePair>[];
  Set<String> _matchedIds = <String>{};

  String? _selectedLeftId;
  String? _wrongRightId;
  String? _hintPairId;

  int _mistakes = 0;
  int _attempts = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  Timer? _feedbackTimer;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _selectedDifficulty = widget.initialDifficulty;
    _startNewRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _elapsedSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _stage != _MatchStage.playing) return;
      setState(() => _elapsedSeconds++);
    });
  }

  void _startNewRound() {
    final pool = widget.controller.allPairs.where((pair) {
      if (_selectedCategory != null && pair.category != _selectedCategory) {
        return false;
      }
      if (_selectedDifficulty != null &&
          pair.difficulty != _selectedDifficulty) {
        return false;
      }
      return true;
    }).toList();

    final source = pool.length >= 2 ? pool : List<OppositePair>.of(widget.controller.allPairs);
    source.shuffle(_random);

    final count = _roundSize.clamp(2, source.length);
    final chosen = source.take(count).toList();
    final shuffledRight = List<OppositePair>.of(chosen)..shuffle(_random);

    // Ensure right column isn't identically ordered to left column when possible.
    if (shuffledRight.length > 1 &&
        List<int>.generate(chosen.length, (i) => i)
            .every((i) => shuffledRight[i].id == chosen[i].id)) {
      final first = shuffledRight.removeAt(0);
      shuffledRight.add(first);
    }

    setState(() {
      _leftItems = chosen;
      _rightItems = shuffledRight;
      _matchedIds = <String>{};
      _selectedLeftId = null;
      _wrongRightId = null;
      _hintPairId = null;
      _mistakes = 0;
      _attempts = 0;
      _stage = _MatchStage.playing;
    });

    _startTimer();
  }

  void _attemptMatch({required String leftId, required String rightId}) {
    if (_stage != _MatchStage.playing) return;
    if (_matchedIds.contains(leftId) || _matchedIds.contains(rightId)) return;

    _attempts++;
    if (leftId == rightId) {
      setState(() {
        _matchedIds.add(leftId);
        _selectedLeftId = null;
        _wrongRightId = null;
        if (_hintPairId == leftId) _hintPairId = null;
      });

      if (_matchedIds.length == _leftItems.length) {
        _timer?.cancel();
        widget.controller.recordWordsStudied(
          _leftItems.map((p) => p.id),
          source: StudySource.matchGame,
        );
        widget.controller.recordStudyActivity(
          count: _leftItems.length.clamp(1, 8),
        );
        setState(() => _stage = _MatchStage.completed);
      }
    } else {
      _feedbackTimer?.cancel();
      setState(() {
        _mistakes++;
        _wrongRightId = rightId;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Not quite a match — try another opposite!'),
            duration: Duration(milliseconds: 1200),
          ),
        );

      _feedbackTimer = Timer(const Duration(milliseconds: 650), () {
        if (mounted) {
          setState(() => _wrongRightId = null);
        }
      });
    }
  }

  void _showHint() {
    for (final item in _leftItems) {
      if (!_matchedIds.contains(item.id)) {
        setState(() {
          _hintPairId = item.id;
          _selectedLeftId = item.id;
        });
        return;
      }
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _accuracy =>
      _attempts == 0 ? 1.0 : (_leftItems.length / _attempts).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Drag & Match'),
        actions: [
          if (_stage == _MatchStage.playing)
            IconButton(
              tooltip: 'Highlight a matching pair',
              onPressed: _showHint,
              icon: Icon(
                Icons.lightbulb_outline_rounded,
                color: _hintPairId != null ? oppor.warning : null,
              ),
            ),
          IconButton(
            tooltip: 'New round',
            onPressed: _startNewRound,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 860,
          child: _stage == _MatchStage.completed
              ? _MatchCompletedView(
                  pairs: _leftItems,
                  accuracy: _accuracy,
                  mistakes: _mistakes,
                  elapsedLabel: _formatTime(_elapsedSeconds),
                  controller: widget.controller,
                  onPlayAgain: _startNewRound,
                  onBack: () => Navigator.of(context).pop(),
                )
              : Column(
                  children: [
                    // Round HUD stats
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                      ),
                      child: Row(
                        children: [
                          _HudStatPill(
                            icon: Icons.check_circle_rounded,
                            label: '${_matchedIds.length}/${_leftItems.length}',
                            color: oppor.success,
                            background: oppor.successContainer,
                          ),
                          const SizedBox(width: 8),
                          _HudStatPill(
                            icon: Icons.timer_outlined,
                            label: _formatTime(_elapsedSeconds),
                            color: oppor.wordAccent,
                            background: oppor.wordContainer,
                          ),
                          const SizedBox(width: 8),
                          _HudStatPill(
                            icon: Icons.close_rounded,
                            label: '$_mistakes',
                            color: _mistakes == 0
                                ? context.colors.onSurfaceVariant
                                : oppor.danger,
                            background: _mistakes == 0
                                ? context.colors.surfaceContainerHighest
                                    .withValues(alpha: 0.6)
                                : oppor.dangerContainer,
                          ),
                          const Spacer(),
                          PopupMenuButton<int>(
                            tooltip: 'Round size',
                            initialValue: _roundSize,
                            onSelected: (size) {
                              if (_roundSize == size) return;
                              _roundSize = size;
                              _startNewRound();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: context.colors.surfaceContainerHighest
                                    .withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_roundSize pairs',
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(Icons.expand_more_rounded, size: 16),
                                ],
                              ),
                            ),
                            itemBuilder: (_) => const [
                              PopupMenuItem<int>(
                                value: 5,
                                child: Text('5 pairs'),
                              ),
                              PopupMenuItem<int>(
                                value: 6,
                                child: Text('6 pairs'),
                              ),
                              PopupMenuItem<int>(
                                value: 8,
                                child: Text('8 pairs'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Progress bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceLg,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                        child: LinearProgressIndicator(
                          value: _leftItems.isEmpty
                              ? 0
                              : _matchedIds.length / _leftItems.length,
                          minHeight: 6,
                          backgroundColor: oppor.wordContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            oppor.success,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXs),

                    // Category filter bar
                    CategoryChipBar(
                      selectedCategory: _selectedCategory,
                      onSelected: (cat) {
                        _selectedCategory = cat;
                        _startNewRound();
                      },
                    ),

                    // Level selector row
                    SizedBox(
                      height: 40,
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
                                _startNewRound();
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
                                  _startNewRound();
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Subtle instruction hint
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        6,
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.drag_indicator_rounded,
                            size: 16,
                            color: context.colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Drag a word to its opposite — or tap left then right.',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Two-column Drag & Match board
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppConstants.spaceLg,
                          AppConstants.spaceXs,
                          AppConstants.spaceLg,
                          AppConstants.space2xl,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left column: Draggable Words
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _ColumnHeading(
                                    label: 'WORD',
                                    color: oppor.wordAccent,
                                  ),
                                  const SizedBox(height: 8),
                                  for (final pair in _leftItems) ...[
                                    _DraggableWordTile(
                                      pair: pair,
                                      isMatched: _matchedIds.contains(pair.id),
                                      isSelected: _selectedLeftId == pair.id,
                                      isHinted: _hintPairId == pair.id,
                                      onTap: () {
                                        if (_matchedIds.contains(pair.id)) {
                                          return;
                                        }
                                        setState(() {
                                          _selectedLeftId =
                                              _selectedLeftId == pair.id
                                                  ? null
                                                  : pair.id;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: AppConstants.spaceSm),
                                  ],
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 34,
                                left: 8,
                                right: 8,
                              ),
                              child: Icon(
                                Icons.compare_arrows_rounded,
                                size: 22,
                                color: context.colors.onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            // Right column: Drop Target Opposites
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _ColumnHeading(
                                    label: 'OPPOSITE',
                                    color: oppor.oppositeAccent,
                                  ),
                                  const SizedBox(height: 8),
                                  for (final pair in _rightItems) ...[
                                    _OppositeDropTile(
                                      pair: pair,
                                      isMatched: _matchedIds.contains(pair.id),
                                      isWrong: _wrongRightId == pair.id,
                                      isHinted: _hintPairId == pair.id,
                                      hasLeftSelected: _selectedLeftId != null,
                                      onDropWord: (draggedId) => _attemptMatch(
                                        leftId: draggedId,
                                        rightId: pair.id,
                                      ),
                                      onTap: () {
                                        if (_selectedLeftId == null) return;
                                        _attemptMatch(
                                          leftId: _selectedLeftId!,
                                          rightId: pair.id,
                                        );
                                      },
                                    ),
                                    const SizedBox(height: AppConstants.spaceSm),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ColumnHeading extends StatelessWidget {
  const _ColumnHeading({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _HudStatPill extends StatelessWidget {
  const _HudStatPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DraggableWordTile extends StatelessWidget {
  const _DraggableWordTile({
    required this.pair,
    required this.isMatched,
    required this.isSelected,
    required this.isHinted,
    required this.onTap,
  });

  final OppositePair pair;
  final bool isMatched;
  final bool isSelected;
  final bool isHinted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final card = _buildBody(context, oppor, isFeedback: false);

    if (isMatched) return card;

    return Draggable<String>(
      data: pair.id,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 170,
          child: _buildBody(context, oppor, isFeedback: true),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: GestureDetector(onTap: onTap, child: card),
    );
  }

  Widget _buildBody(
    BuildContext context,
    OpporColors oppor, {
    required bool isFeedback,
  }) {
    final bg = isMatched
        ? oppor.successContainer.withValues(alpha: 0.72)
        : isSelected
            ? oppor.wordContainer
            : isHinted
                ? oppor.warningContainer.withValues(alpha: 0.75)
                : Theme.of(context).cardTheme.color ?? context.colors.surface;

    final border = isMatched
        ? oppor.success
        : isSelected
            ? oppor.wordAccent
            : isHinted
                ? oppor.warning
                : oppor.cardBorder;

    return AnimatedContainer(
      duration: AppConstants.fastDuration,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spaceSm,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(
          color: border,
          width: (isSelected || isHinted || isMatched) ? 1.8 : 1.0,
        ),
        boxShadow: isFeedback
            ? <BoxShadow>[
                BoxShadow(
                  color: oppor.wordAccent.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Icon(
            isMatched
                ? Icons.check_circle_rounded
                : Icons.drag_indicator_rounded,
            size: 18,
            color: isMatched ? oppor.success : oppor.wordAccent,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  pair.word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: isMatched ? oppor.success : oppor.wordAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  pair.wordPhonetic,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OppositeDropTile extends StatelessWidget {
  const _OppositeDropTile({
    required this.pair,
    required this.isMatched,
    required this.isWrong,
    required this.isHinted,
    required this.hasLeftSelected,
    required this.onDropWord,
    required this.onTap,
  });

  final OppositePair pair;
  final bool isMatched;
  final bool isWrong;
  final bool isHinted;
  final bool hasLeftSelected;
  final ValueChanged<String> onDropWord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !isMatched,
      onAcceptWithDetails: (details) => onDropWord(details.data),
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty;

        final bg = isMatched
            ? oppor.successContainer.withValues(alpha: 0.72)
            : isWrong
                ? oppor.dangerContainer
                : isHovering
                    ? oppor.oppositeContainer
                    : isHinted
                        ? oppor.warningContainer.withValues(alpha: 0.75)
                        : Theme.of(context).cardTheme.color ??
                            context.colors.surface;

        final border = isMatched
            ? oppor.success
            : isWrong
                ? oppor.danger
                : isHovering
                    ? oppor.oppositeAccent
                    : isHinted
                        ? oppor.warning
                        : hasLeftSelected
                            ? oppor.oppositeAccent.withValues(alpha: 0.45)
                            : oppor.cardBorder;

        return GestureDetector(
          onTap: isMatched ? null : onTap,
          child: AnimatedContainer(
            duration: AppConstants.fastDuration,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.spaceSm,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(
                color: border,
                width: (isHovering || isWrong || isHinted || isMatched)
                    ? 1.9
                    : 1.0,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        pair.opposite,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: isMatched
                              ? oppor.success
                              : isWrong
                                  ? oppor.danger
                                  : oppor.oppositeAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        isMatched ? 'Matched: ${pair.word}' : pair.oppositePhonetic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: isMatched
                              ? oppor.success
                              : context.colors.onSurfaceVariant,
                          fontSize: 10,
                          fontWeight:
                              isMatched ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isMatched
                      ? Icons.verified_rounded
                      : isWrong
                          ? Icons.error_outline_rounded
                          : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: isMatched
                      ? oppor.success
                      : isWrong
                          ? oppor.danger
                          : oppor.oppositeAccent.withValues(alpha: 0.65),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MatchCompletedView extends StatelessWidget {
  const _MatchCompletedView({
    required this.pairs,
    required this.accuracy,
    required this.mistakes,
    required this.elapsedLabel,
    required this.controller,
    required this.onPlayAgain,
    required this.onBack,
  });

  final List<OppositePair> pairs;
  final double accuracy;
  final int mistakes;
  final String elapsedLabel;
  final OpporController controller;
  final VoidCallback onPlayAgain;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final pct = (accuracy * 100).round();
    final stars = mistakes == 0
        ? 3
        : mistakes <= 2
            ? 2
            : 1;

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
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 3; i++)
                      Icon(
                        i <= stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 32,
                        color: i <= stars
                            ? oppor.warning
                            : context.colors.onSurfaceVariant
                                .withValues(alpha: 0.35),
                      ),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceSm),
                ProgressRing(
                  progress: accuracy,
                  size: 116,
                  strokeWidth: 10,
                  activeColor: oppor.success,
                  trackColor: oppor.successContainer,
                  child: Text(
                    '$pct%',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: oppor.success,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  mistakes == 0 ? 'Perfect Match!' : 'Round Complete!',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You connected all ${pairs.length} opposite word pairs.',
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
                          color: oppor.wordContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              elapsedLabel,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.wordAccent,
                                fontWeight: FontWeight.w900,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              'Time',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.wordAccent,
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
                          color: oppor.successContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${pairs.length}',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Matched',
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
                              '$mistakes',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.danger,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Mistakes',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.danger,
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
                      onPressed: onPlayAgain,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Play Again'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Done'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),
        Text(
          'Connected Pairs',
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return Column(
              children: [
                for (final pair in pairs) ...[
                  Card(
                    child: ListTile(
                      title: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            pair.word,
                            style: TextStyle(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Icon(Icons.compare_arrows_rounded, size: 16),
                          Text(
                            pair.opposite,
                            style: TextStyle(
                              color: oppor.oppositeAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        '${pair.wordPhonetic}  •  ${pair.oppositePhonetic}',
                      ),
                      trailing: IconButton(
                        tooltip: controller.isSaved(pair.id)
                            ? 'Remove bookmark'
                            : 'Save pair',
                        onPressed: () => controller.toggleSaved(pair.id),
                        icon: Icon(
                          controller.isSaved(pair.id)
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: controller.isSaved(pair.id)
                              ? oppor.wordAccent
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

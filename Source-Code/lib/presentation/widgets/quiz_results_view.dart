import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_result.dart';
import '../controllers/oppor_controller.dart';
import '../screens/word_detail_screen.dart';
import 'progress_ring.dart';

enum _ReviewFilter { all, correct, mistakes }

/// Detailed post-quiz result screen showing overall score, accuracy ring,
/// star rating, streak/points KPIs, filterable review (`All` / `Correct` /
/// `Mistakes`), one-tap bookmarking of mistakes, and targeted retry actions.
class QuizResultsView extends StatefulWidget {
  const QuizResultsView({
    super.key,
    required this.result,
    required this.bestStreak,
    required this.controller,
    required this.onRetake,
    required this.onRetryMistakes,
    required this.onNewQuiz,
  });

  final QuizResult result;
  final int bestStreak;
  final OpporController controller;
  final VoidCallback onRetake;
  final ValueChanged<Set<String>> onRetryMistakes;
  final VoidCallback onNewQuiz;

  @override
  State<QuizResultsView> createState() => _QuizResultsViewState();
}

class _QuizResultsViewState extends State<QuizResultsView> {
  _ReviewFilter _filter = _ReviewFilter.all;

  @override
  void initState() {
    super.initState();
    // If learner made mistakes, keep All visible so they see both wins & misses.
    _filter = _ReviewFilter.all;
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final result = widget.result;
    final mistakes =
        result.answers.where((record) => !record.isCorrect).toList();
    final corrects =
        result.answers.where((record) => record.isCorrect).toList();
    final mistakeIds = mistakes.map((m) => m.pairId).toSet();

    final visibleRecords = switch (_filter) {
      _ReviewFilter.all => result.answers,
      _ReviewFilter.correct => corrects,
      _ReviewFilter.mistakes => mistakes,
    };

    final accent = result.percentage >= 80
        ? oppor.success
        : result.percentage >= 50
            ? oppor.warning
            : oppor.oppositeAccent;
    final accentBg = result.percentage >= 80
        ? oppor.successContainer
        : result.percentage >= 50
            ? oppor.warningContainer
            : oppor.oppositeContainer;

    final stars = result.percentage >= 90
        ? 3
        : result.percentage >= 65
            ? 2
            : 1;

    final gradeIcon = result.percentage >= 90
        ? Icons.emoji_events_rounded
        : result.percentage >= 70
            ? Icons.workspace_premium_rounded
            : Icons.school_rounded;

    final feedbackSubtitle = result.percentage == 100
        ? 'Perfect score! Every opposite pair mastered.'
        : result.percentage >= 80
            ? 'Strong accuracy — review the few misses to lock in 100%.'
            : result.percentage >= 50
                ? 'Solid progress! Saving mistakes helps you remember faster.'
                : 'Great warm-up — retry your mistakes below to build confidence.';

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final unsavedMistakeCount = mistakeIds
            .where((id) => !widget.controller.isSaved(id))
            .length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceMd,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // ── 1. Hero Score Summary Card ───────────────────────────────
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[oppor.heroStart, oppor.heroEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: oppor.heroStart.withValues(alpha: 0.24),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceLg),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 3; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Icon(
                              i <= stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: i == 2 ? 36 : 28,
                              color: i <= stars
                                  ? const Color(0xFFFFD86B)
                                  : Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    ProgressRing(
                      progress: result.accuracy,
                      size: 126,
                      strokeWidth: 11,
                      activeColor: result.percentage >= 75
                          ? const Color(0xFF7CEBC5)
                          : const Color(0xFFFFD1B3),
                      trackColor: Colors.white.withValues(alpha: 0.2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${result.percentage}%',
                            style: context.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            '${result.correctCount}/${result.totalCount}',
                            style: context.textTheme.labelMedium?.copyWith(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(gradeIcon, color: const Color(0xFFFFD86B), size: 22),
                        const SizedBox(width: 6),
                        Text(
                          result.gradeLabel,
                          style: context.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      feedbackSubtitle,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.86),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _HeroTag(
                          icon: Icons.quiz_outlined,
                          label: result.mode.label,
                        ),
                        if (result.isTimed)
                          _HeroTag(
                            icon: Icons.timer_rounded,
                            label: 'Timed ${result.secondsPerQuestion}s',
                          ),
                        _HeroTag(
                          icon: Icons.category_outlined,
                          label: result.categoryFilter ?? 'All categories',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // ── 2. 4-Tile KPI Score Breakdown ────────────────────────────
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 4 : 2;
                const spacing = AppConstants.spaceSm;
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                final statsTiles = <Widget>[
                  _ResultStatTile(
                    icon: Icons.check_circle_rounded,
                    value: '${result.correctCount}',
                    label: 'Correct',
                    accent: oppor.success,
                    background: oppor.successContainer,
                  ),
                  _ResultStatTile(
                    icon: Icons.cancel_rounded,
                    value: '${mistakes.length}',
                    label: 'Mistakes',
                    accent: oppor.danger,
                    background: oppor.dangerContainer,
                  ),
                  _ResultStatTile(
                    icon: Icons.local_fire_department_rounded,
                    value: '${widget.bestStreak}x',
                    label: 'Best Streak',
                    accent: oppor.oppositeAccent,
                    background: oppor.oppositeContainer,
                  ),
                  _ResultStatTile(
                    icon: result.isTimed
                        ? Icons.bolt_rounded
                        : Icons.pie_chart_rounded,
                    value: result.isTimed
                        ? '${result.scorePoints}'
                        : '${result.percentage}%',
                    label: result.isTimed ? 'Score Pts' : 'Accuracy',
                    accent: accent,
                    background: accentBg,
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final tile in statsTiles)
                      SizedBox(width: tileWidth, child: tile),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // ── 3. Accuracy Breakdown Bar ────────────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Performance Breakdown',
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${result.correctCount} right • ${mistakes.length} wrong',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                      child: SizedBox(
                        height: 12,
                        child: Row(
                          children: [
                            if (result.correctCount > 0)
                              Expanded(
                                flex: result.correctCount,
                                child: Container(color: oppor.success),
                              ),
                            if (mistakes.isNotEmpty)
                              Expanded(
                                flex: mistakes.length,
                                child: Container(color: oppor.danger),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // ── 4. Action Buttons ────────────────────────────────────────
            if (mistakeIds.isNotEmpty) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => widget.onRetryMistakes(mistakeIds),
                  style: FilledButton.styleFrom(
                    backgroundColor: oppor.warning,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 50),
                  ),
                  icon: const Icon(Icons.replay_rounded, size: 19),
                  label: Text(
                    'Retry ${mistakeIds.length} ${mistakeIds.length == 1 ? 'Mistake' : 'Mistakes'}',
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceXs),
            ],
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: widget.onRetake,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Retake Quiz'),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceXs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.onNewQuiz,
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('New Quiz'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // ── 5. Filterable Question-by-Question Review ────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detailed Review',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (unsavedMistakeCount > 0)
                  TextButton.icon(
                    onPressed: () {
                      widget.controller.saveMultiple(mistakeIds);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Saved $unsavedMistakeCount missed ${unsavedMistakeCount == 1 ? 'pair' : 'pairs'} to revisit later.',
                            ),
                          ),
                        );
                    },
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                    label: const Text('Save mistakes'),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceXs),
            SegmentedButton<_ReviewFilter>(
              segments: [
                ButtonSegment<_ReviewFilter>(
                  value: _ReviewFilter.all,
                  label: Text('All (${result.answers.length})'),
                ),
                ButtonSegment<_ReviewFilter>(
                  value: _ReviewFilter.correct,
                  label: Text('Correct (${corrects.length})'),
                ),
                ButtonSegment<_ReviewFilter>(
                  value: _ReviewFilter.mistakes,
                  label: Text('Mistakes (${mistakes.length})'),
                ),
              ],
              selected: <_ReviewFilter>{_filter},
              onSelectionChanged: (set) => setState(() => _filter = set.first),
            ),
            const SizedBox(height: AppConstants.spaceMd),

            if (visibleRecords.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceXl),
                  child: Column(
                    children: [
                      Icon(
                        _filter == _ReviewFilter.mistakes
                            ? Icons.celebration_rounded
                            : Icons.info_outline_rounded,
                        size: 36,
                        color: oppor.success,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _filter == _ReviewFilter.mistakes
                            ? 'Zero mistakes — flawless round!'
                            : 'No answers in this filter yet.',
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (final record in visibleRecords) ...[
                _DetailedReviewCard(
                  questionNumber: result.answers.indexOf(record) + 1,
                  record: record,
                  pair: widget.controller.findById(record.pairId),
                  controller: widget.controller,
                ),
                const SizedBox(height: AppConstants.spaceSm),
              ],
          ],
        );
      },
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultStatTile extends StatelessWidget {
  const _ResultStatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    required this.background,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceSm + 2),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailedReviewCard extends StatelessWidget {
  const _DetailedReviewCard({
    required this.questionNumber,
    required this.record,
    required this.pair,
    required this.controller,
  });

  final int questionNumber;
  final QuizAnswerRecord record;
  final OppositePair? pair;
  final OpporController controller;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final saved = controller.isSaved(record.pairId);
    final isTimedOut = record.selectedAnswer == 'Time ran out';
    final statusColor = record.isCorrect ? oppor.success : oppor.danger;
    final statusBg =
        record.isCorrect ? oppor.successContainer : oppor.dangerContainer;
    final statusLabel = record.isCorrect
        ? 'Correct'
        : isTimedOut
            ? "Time's Up"
            : 'Mistake';

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        side: BorderSide(
          color: statusColor.withValues(alpha: record.isCorrect ? 0.25 : 0.4),
        ),
      ),
      child: InkWell(
        onTap: pair == null
            ? null
            : () => showWordDetailScreen(
                  context: context,
                  controller: controller,
                  pair: pair!,
                ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top badge row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerHighest
                          .withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Q$questionNumber',
                      style: context.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          record.isCorrect
                              ? Icons.check_circle_rounded
                              : isTimedOut
                                  ? Icons.timer_off_rounded
                                  : Icons.cancel_rounded,
                          size: 13,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: saved ? 'Remove bookmark' : 'Save pair to revisit',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => controller.toggleSaved(record.pairId),
                    icon: Icon(
                      saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      size: 20,
                      color: saved
                          ? oppor.wordAccent
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Question prompt
              Text(
                record.prompt,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (pair != null) ...[
                const SizedBox(height: 2),
                Text(
                  '${pair!.word} ${pair!.wordPhonetic}  ↔  ${pair!.opposite} ${pair!.oppositePhonetic}',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spaceSm),

              // Answer comparison chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (!record.isCorrect)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: oppor.dangerContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isTimedOut
                                ? Icons.timer_off_outlined
                                : Icons.close_rounded,
                            size: 14,
                            color: oppor.danger,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Your answer: ${record.selectedAnswer}',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: oppor.danger,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: oppor.successContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: oppor.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Correct: ${record.correctAnswer}',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: oppor.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Explanation
              Text(
                record.explanation,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              if (pair != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Tap to view full meaning & examples',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: oppor.wordAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                      color: oppor.wordAccent,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

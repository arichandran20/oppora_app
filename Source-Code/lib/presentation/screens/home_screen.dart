import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_stats.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/metric_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/word_comparison_banner.dart';
import 'word_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  Widget build(BuildContext context) {
    final stats = controller.stats;
    final wordOfDay = controller.wordOfTheDay;
    final oppor = context.opporColors;
    final brightness = Theme.of(context).brightness;

    return SafeArea(
      child: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceMd,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // Top bar with brand & theme toggle
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [oppor.heroStart, oppor.heroEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.compare_arrows_rounded,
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
                        AppConstants.appName,
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        '${AppConstants.domainName}  •  English Opposites',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: _themeTooltip(controller.themeMode),
                  onPressed: controller.cycleThemeMode,
                  icon: Icon(_themeIcon(controller.themeMode)),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),

            // Hero daily progress card
            _DailyHeroCard(
              stats: stats,
              onStartFlashcards: () => controller.openFlashcards(
                filter: FlashcardDeckFilter.unmastered,
              ),
              onStartQuiz: controller.openQuizTab,
            ),
            const SizedBox(height: AppConstants.spaceLg),

            // Compact responsive metrics grid
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 4 : 2;
                const spacing = AppConstants.spaceSm;
                final tileWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;
                final metrics = <Widget>[
                  MetricTile(
                    icon: Icons.verified_rounded,
                    value: '${stats.masteredCount}/${stats.totalPairs}',
                    label: 'Mastered',
                    accentColor: oppor.success,
                    containerColor: oppor.successContainer,
                    onTap: controller.openSavedTab,
                  ),
                  MetricTile(
                    icon: Icons.bookmark_rounded,
                    value: '${stats.savedCount}',
                    label: 'Saved Pairs',
                    accentColor: oppor.wordAccent,
                    containerColor: oppor.wordContainer,
                    onTap: controller.openSavedTab,
                  ),
                  MetricTile(
                    icon: Icons.local_fire_department_rounded,
                    value: '${stats.streakDays}d',
                    label: 'Study Streak',
                    accentColor: oppor.oppositeAccent,
                    containerColor: oppor.oppositeContainer,
                  ),
                  MetricTile(
                    icon: Icons.insights_rounded,
                    value: stats.quizzesTaken == 0
                        ? '—'
                        : '${(stats.averageAccuracy * 100).round()}%',
                    label: 'Avg Accuracy',
                    accentColor: oppor.warning,
                    containerColor: oppor.warningContainer,
                    onTap: controller.openQuizTab,
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final tile in metrics)
                      SizedBox(width: tileWidth, child: tile),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // Word of the Day spotlight
            SectionHeader(
              title: 'Word Pair of the Day',
              subtitle: 'Learn one contrast deeply every day',
              actionLabel: 'Study',
              onAction: () => showWordDetailScreen(
                context: context,
                controller: controller,
                pair: wordOfDay,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            _WordOfDayCard(
              pair: wordOfDay,
              isSaved: controller.isSaved(wordOfDay.id),
              onToggleSaved: () => controller.toggleSaved(wordOfDay.id),
              onOpen: () => showWordDetailScreen(
                context: context,
                controller: controller,
                pair: wordOfDay,
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // Quick Practice actions
            const SectionHeader(
              title: 'Practice Modes',
              subtitle: 'Build confidence with focused activities',
            ),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = <Widget>[
                  _PracticeActionCard(
                    icon: Icons.style_rounded,
                    title: 'Flashcards',
                    subtitle: 'Flip, recall & mark pairs mastered',
                    accentColor: oppor.wordAccent,
                    containerColor: oppor.wordContainer,
                    onTap: () => controller.openFlashcards(),
                  ),
                  _PracticeActionCard(
                    icon: Icons.quiz_rounded,
                    title: 'Quick Quiz',
                    subtitle: 'MCQs, context blanks & true/false',
                    accentColor: oppor.oppositeAccent,
                    containerColor: oppor.oppositeContainer,
                    onTap: controller.openQuizTab,
                  ),
                  _PracticeActionCard(
                    icon: Icons.search_rounded,
                    title: 'Explore Library',
                    subtitle: 'Search all ${controller.allPairs.length} opposite pairs',
                    accentColor: oppor.success,
                    containerColor: oppor.successContainer,
                    onTap: () => controller.setTab(1),
                  ),
                ];

                if (constraints.maxWidth >= 700) {
                  return Row(
                    children: [
                      for (var i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i < cards.length - 1)
                          const SizedBox(width: AppConstants.spaceSm),
                      ],
                    ],
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      cards[i],
                      if (i < cards.length - 1)
                        const SizedBox(height: AppConstants.spaceSm),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // Categories Grid
            SectionHeader(
              title: 'Browse Categories',
              subtitle: 'Focused collections by topic',
              actionLabel: 'See all',
              onAction: () => controller.setTab(1),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900
                    ? 3
                    : constraints.maxWidth >= 520
                        ? 2
                        : 1;
                const spacing = AppConstants.spaceSm;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final category in WordCategory.values)
                      SizedBox(
                        width: width,
                        child: _CategoryProgressCard(
                          category: category,
                          total: controller.countByCategory(category),
                          mastered:
                              controller.masteredCountByCategory(category),
                          accentColor: category.accentColor(brightness),
                          onTap: () =>
                              controller.openExploreWithCategory(category),
                        ),
                      ),
                  ],
                );
              },
            ),

            // Recent quiz activity snippet if available
            if (controller.quizHistory.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spaceXl),
              SectionHeader(
                title: 'Recent Quiz Activity',
                actionLabel: 'History',
                onAction: controller.openSavedTab,
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Card(
                child: Column(
                  children: [
                    for (var i = 0;
                        i < controller.quizHistory.take(3).length;
                        i++) ...[
                      Builder(
                        builder: (context) {
                          final item = controller.quizHistory[i];
                          final good = item.percentage >= 70;
                          return ListTile(
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: good
                                    ? oppor.successContainer
                                    : oppor.warningContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.mode.icon,
                                color: good ? oppor.success : oppor.warning,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              item.mode.label,
                              style: context.textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              '${item.categoryFilter ?? 'All categories'}  •  ${formatShortDate(item.completedAt)}',
                            ),
                            trailing: Text(
                              '${item.correctCount}/${item.totalCount} (${item.percentage}%)',
                              style: context.textTheme.labelLarge?.copyWith(
                                color: good ? oppor.success : oppor.warning,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      if (i < controller.quizHistory.take(3).length - 1)
                        const Divider(indent: 72),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _themeIcon(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => Icons.light_mode_outlined,
      ThemeMode.dark => Icons.dark_mode_outlined,
      ThemeMode.system => Icons.brightness_auto_outlined,
    };
  }

  String _themeTooltip(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Theme: Light (tap to switch)',
      ThemeMode.dark => 'Theme: Dark (tap to switch)',
      ThemeMode.system => 'Theme: System (tap to switch)',
    };
  }
}

class _DailyHeroCard extends StatelessWidget {
  const _DailyHeroCard({
    required this.stats,
    required this.onStartFlashcards,
    required this.onStartQuiz,
  });

  final StudyStats stats;
  final VoidCallback onStartFlashcards;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final goalReached = stats.isDailyGoalReached;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [oppor.heroStart, oppor.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        boxShadow: [
          BoxShadow(
            color: oppor.heroStart.withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ring = ProgressRing(
            progress: stats.dailyProgress,
            size: 86,
            strokeWidth: 8,
            activeColor:
                goalReached ? const Color(0xFF7CEBC5) : Colors.white,
            trackColor: Colors.white.withValues(alpha: 0.22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stats.reviewedToday}/${stats.dailyGoal}',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  'today',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          );

          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  goalReached ? 'DAILY GOAL REACHED' : 'DAILY LEARNING GOAL',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                goalReached
                    ? 'Fantastic momentum today!'
                    : 'Build mastery with clear contrasts',
                style: context.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                goalReached
                    ? 'Take a quick quiz to lock in what you learned.'
                    : 'Study opposite words with real examples, flashcards, and guided quizzes.',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceXs,
                children: [
                  FilledButton.icon(
                    onPressed: onStartFlashcards,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: oppor.heroStart,
                    ),
                    icon: const Icon(Icons.style_rounded, size: 18),
                    label: const Text('Start Flashcards'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onStartQuiz,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                    icon: const Icon(Icons.quiz_outlined, size: 18),
                    label: const Text('Take Quiz'),
                  ),
                ],
              ),
            ],
          );

          if (constraints.maxWidth >= 430) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: copy),
                const SizedBox(width: AppConstants.spaceMd),
                ring,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              copy,
              const SizedBox(height: AppConstants.spaceMd),
              ring,
            ],
          );
        },
      ),
    );
  }
}

class _WordOfDayCard extends StatelessWidget {
  const _WordOfDayCard({
    required this.pair,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onOpen,
  });

  final OppositePair pair;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final exampleStyle = context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface,
        ) ??
        const TextStyle();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DifficultyBadge(level: pair.difficulty, compact: true),
                  const SizedBox(width: AppConstants.spaceXs),
                  Text(
                    '${pair.category.label}  •  ${pair.partOfSpeech.abbreviation}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleSaved,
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
              const SizedBox(height: AppConstants.spaceSm),
              WordComparisonBanner(pair: pair, compact: true),
              const SizedBox(height: AppConstants.spaceSm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spaceSm),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      buildHighlightedSentence(
                        text: '"${pair.wordExample}"',
                        target: pair.word,
                        baseStyle: exampleStyle,
                        highlightStyle: exampleStyle.copyWith(
                          color: oppor.wordAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      buildHighlightedSentence(
                        text: '"${pair.oppositeExample}"',
                        target: pair.opposite,
                        baseStyle: exampleStyle,
                        highlightStyle: exampleStyle.copyWith(
                          color: oppor.oppositeAccent,
                          fontWeight: FontWeight.w700,
                        ),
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

class _PracticeActionCard extends StatelessWidget {
  const _PracticeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.containerColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color containerColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Icon(icon, color: accentColor, size: 24),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: context.colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryProgressCard extends StatelessWidget {
  const _CategoryProgressCard({
    required this.category,
    required this.total,
    required this.mastered,
    required this.accentColor,
    required this.onTap,
  });

  final WordCategory category;
  final int total;
  final int mastered;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : mastered / total;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.icon, color: accentColor, size: 20),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '$total pairs',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$mastered/$total',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                category.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: accentColor.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

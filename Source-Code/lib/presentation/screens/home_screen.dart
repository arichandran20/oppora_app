import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_stats.dart';
import '../../domain/entities/word_enums.dart';
import '../../domain/usecases/smart_search_pairs.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/metric_tile.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/word_comparison_banner.dart';
import 'fill_blanks_screen.dart';
import 'leaderboard_screen.dart';
import 'match_game_screen.dart';
import 'profile_screen.dart';
import 'splash_screen.dart';
import 'word_detail_screen.dart';
import 'word_scramble_screen.dart';

/// Professional learning dashboard bringing together global search, daily word
/// spotlight, category mastery, overall progress, and quick study actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _quickSearchController = TextEditingController();
  int _dailyOffset = 0;

  static const List<String> _trendingQueries = <String>[
    'Brave',
    'Ancient',
    'Calm',
    'Abundant',
    'Zenith',
  ];

  @override
  void dispose() {
    _quickSearchController.dispose();
    super.dispose();
  }

  void _submitSearch(String raw) {
    final query = raw.trim();
    if (query.isEmpty) {
      widget.controller.setTab(1);
      return;
    }
    _quickSearchController.clear();
    FocusScope.of(context).unfocus();
    widget.controller.openExploreWithQuery(query);
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final stats = controller.stats;
    final allPairs = controller.allPairs;
    final dailyBaseIndex = allPairs.indexOf(controller.wordOfTheDay);
    final wordOfDay = _dailyOffset == 0
        ? controller.wordOfTheDay
        : allPairs[(dailyBaseIndex + _dailyOffset) % allPairs.length];
    final oppor = context.opporColors;
    final brightness = Theme.of(context).brightness;
    final user = controller.currentUser;
    final displayName =
        user != null && !user.isGuest ? user.firstName : 'Learner';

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
            // ── 1. Personalized Header ───────────────────────────────────
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[oppor.heroStart, oppor.heroEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const OpporaLogoMark(size: 44),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_timeGreeting()}, $displayName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${AppConstants.appName}  •  ${AppConstants.domainName} Learning Studio',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: _themeTooltip(controller.themeMode),
                  onPressed: controller.cycleThemeMode,
                  icon: Icon(_themeIcon(controller.themeMode), size: 20),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => showProfileScreen(
                    context: context,
                    controller: controller,
                  ),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  child: Tooltip(
                    message: 'Open profile, themes & achievements',
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: oppor.wordContainer,
                      foregroundColor: oppor.wordAccent,
                      child: Text(
                        user?.initials ?? 'OP',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),

            // ── 2. Prominent Global Smart Search Bar ─────────────────────
            _DashboardSearchBar(
              controller: _quickSearchController,
              appController: controller,
              trendingQueries: _trendingQueries,
              totalPairs: stats.totalPairs,
              onSubmit: _submitSearch,
              onPickTrending: _submitSearch,
            ),

            // ── 2.5 Daily Motivational Nudge / Streak Guard ──────────────
            if (controller.reminderSettings.motivationalEnabled) ...[
              const SizedBox(height: AppConstants.spaceMd),
              Card(
                color: stats.isDailyGoalReached
                    ? oppor.successContainer.withValues(alpha: 0.55)
                    : oppor.wordContainer.withValues(alpha: 0.48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  side: BorderSide(
                    color: (stats.isDailyGoalReached
                            ? oppor.success
                            : oppor.wordAccent)
                        .withValues(alpha: 0.25),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  onTap: () => showLeaderboardScreen(
                    context: context,
                    controller: controller,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spaceMd,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          stats.isDailyGoalReached
                              ? Icons.celebration_rounded
                              : Icons.notifications_active_outlined,
                          size: 20,
                          color: stats.isDailyGoalReached
                              ? oppor.success
                              : oppor.wordAccent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                controller.todayMotivationQuote,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (controller.reminderSettings.enabled)
                                Text(
                                  'Daily reminder: ${controller.reminderSettings.formattedTime}  •  Tap for Leaderboard',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 10,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppConstants.spaceLg),

            // ── 3. Progress Hero Card ────────────────────────────────────
            _ProgressHeroCard(
              stats: stats,
              onStartFlashcards: () => controller.openFlashcards(
                filter: FlashcardDeckFilter.unmastered,
              ),
              onStartQuiz: controller.openQuizTab,
            ),
            const SizedBox(height: AppConstants.spaceMd),

            // ── 4. KPI Progress Metrics Row ──────────────────────────────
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
                    label: 'Quiz Accuracy',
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

            // ── 5. Daily Opposite Word Spotlight ─────────────────────────
            SectionHeader(
              title: 'Daily Opposite Word',
              subtitle: _dailyOffset == 0
                  ? 'Today\'s featured pair with meanings & examples'
                  : 'Bonus featured pick — tap "Today" to reset',
              actionLabel: 'Study details',
              onAction: () => showWordDetailScreen(
                context: context,
                controller: controller,
                pair: wordOfDay,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            _DailyWordSpotlightCard(
              pair: wordOfDay,
              isTodayPick: _dailyOffset == 0,
              isSaved: controller.isSaved(wordOfDay.id),
              isMastered: controller.isMastered(wordOfDay.id),
              onToggleSaved: () => controller.toggleSaved(wordOfDay.id),
              onToggleMastered: () => controller.toggleMastered(wordOfDay.id),
              onSpeakPair: () => controller.speakPair(wordOfDay),
              onNextPair: () => setState(() => _dailyOffset++),
              onResetToday: () => setState(() => _dailyOffset = 0),
              onOpen: () => showWordDetailScreen(
                context: context,
                controller: controller,
                pair: wordOfDay,
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // ── 6. Quick Actions Grid ────────────────────────────────────
            const SectionHeader(
              title: 'Quick Actions',
              subtitle: 'Jump straight into focused practice',
            ),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 780 ? 4 : 2;
                const spacing = AppConstants.spaceSm;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                final actions = <Widget>[
                  _QuickActionTile(
                    icon: Icons.style_rounded,
                    title: 'Flashcards',
                    subtitle: '3D flip deck',
                    accentColor: oppor.wordAccent,
                    containerColor: oppor.wordContainer,
                    onTap: () => controller.openFlashcards(),
                  ),
                  _QuickActionTile(
                    icon: Icons.quiz_rounded,
                    title: 'MCQ Quiz',
                    subtitle: '4-option test',
                    accentColor: oppor.oppositeAccent,
                    containerColor: oppor.oppositeContainer,
                    onTap: controller.openQuizTab,
                  ),
                  _QuickActionTile(
                    icon: Icons.extension_rounded,
                    title: 'Drag & Match',
                    subtitle: 'Connect pairs',
                    accentColor: oppor.success,
                    containerColor: oppor.successContainer,
                    onTap: () => showMatchGameScreen(
                      context: context,
                      controller: controller,
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.bookmark_rounded,
                    title: 'Saved Deck',
                    subtitle: '${stats.savedCount} bookmarked',
                    accentColor: oppor.warning,
                    containerColor: oppor.warningContainer,
                    onTap: () => controller.openFlashcards(
                      filter: FlashcardDeckFilter.saved,
                    ),
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final tile in actions)
                      SizedBox(width: cardWidth, child: tile),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceSm),
            // Highlighted Fill-in-the-Blanks & Word Scramble quick practice strip
            LayoutBuilder(
              builder: (context, constraints) {
                final blanksCard = Card(
                  clipBehavior: Clip.antiAlias,
                  color: oppor.oppositeContainer.withValues(alpha: 0.48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                    side: BorderSide(
                      color: oppor.oppositeAccent.withValues(alpha: 0.28),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => showFillBlanksScreen(
                      context: context,
                      controller: controller,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceMd,
                        vertical: AppConstants.spaceSm + 2,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: oppor.oppositeAccent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.edit_note_rounded,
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
                                  'Fill in the Blanks',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Word bank or typing practice',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: oppor.oppositeAccent,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                final scrambleCard = Card(
                  clipBehavior: Clip.antiAlias,
                  color: oppor.successContainer.withValues(alpha: 0.52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                    side: BorderSide(
                      color: oppor.success.withValues(alpha: 0.28),
                    ),
                  ),
                  child: InkWell(
                    onTap: () => showWordScrambleScreen(
                      context: context,
                      controller: controller,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceMd,
                        vertical: AppConstants.spaceSm + 2,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: oppor.success,
                              borderRadius: BorderRadius.circular(12),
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
                                  'Word Scramble',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Unscramble opposite words',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: oppor.success,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );

                if (constraints.maxWidth >= 560) {
                  return Row(
                    children: [
                      Expanded(child: blanksCard),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(child: scrambleCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    blanksCard,
                    const SizedBox(height: AppConstants.spaceSm),
                    scrambleCard,
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // ── 6.5 Learning Levels (Beginner, Intermediate, Advanced) ────
            const SectionHeader(
              title: 'Learning Levels',
              subtitle: 'Progress step-by-step from basics to fluency',
            ),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 820 ? 3 : 1;
                const spacing = AppConstants.spaceSm;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final level in DifficultyLevel.values)
                      SizedBox(
                        width: width,
                        child: _LearningLevelCard(
                          level: level,
                          total: controller.countByDifficulty(level),
                          mastered: controller.masteredCountByDifficulty(level),
                          accentColor: level.accentColor(brightness),
                          onStudy: () =>
                              controller.openExploreWithDifficulty(level),
                          onFlashcards: () => controller.openFlashcards(
                            difficulty: level,
                          ),
                          onQuiz: () =>
                              controller.openQuizWithDifficulty(level),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // ── 7. Categories with Mastery Progress ──────────────────────
            SectionHeader(
              title: 'Categories',
              subtitle: 'Organized collections with mastery tracking',
              actionLabel: 'Browse all',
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
                        child: _CategoryMasteryCard(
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
            const SizedBox(height: AppConstants.spaceXl),

            // ── 8. Recent Activity / Quiz Readiness ──────────────────────
            SectionHeader(
              title: 'Recent Activity',
              actionLabel:
                  controller.quizHistory.isNotEmpty ? 'See history' : null,
              onAction: controller.quizHistory.isNotEmpty
                  ? controller.openSavedTab
                  : null,
            ),
            const SizedBox(height: AppConstants.spaceSm),
            if (controller.quizHistory.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceLg),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: oppor.oppositeContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Icon(
                          Icons.rocket_launch_rounded,
                          color: oppor.oppositeAccent,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Take your first quick quiz',
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Track accuracy and spot opposite pairs worth revisiting.',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      FilledButton.tonal(
                        onPressed: controller.openQuizTab,
                        child: const Text('Start'),
                      ),
                    ],
                  ),
                ),
              )
            else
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
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${item.categoryFilter ?? 'All categories'}  •  ${formatShortDate(item.completedAt)}',
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: good
                                    ? oppor.successContainer
                                    : oppor.warningContainer,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Text(
                                '${item.correctCount}/${item.totalCount}  ${item.percentage}%',
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: good ? oppor.success : oppor.warning,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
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

class _DashboardSearchBar extends StatefulWidget {
  const _DashboardSearchBar({
    required this.controller,
    required this.appController,
    required this.trendingQueries,
    required this.totalPairs,
    required this.onSubmit,
    required this.onPickTrending,
  });

  final TextEditingController controller;
  final OpporController appController;
  final List<String> trendingQueries;
  final int totalPairs;
  final ValueChanged<String> onSubmit;
  final ValueChanged<String> onPickTrending;

  @override
  State<_DashboardSearchBar> createState() => _DashboardSearchBarState();
}

class _DashboardSearchBarState extends State<_DashboardSearchBar> {
  String _liveQuery = '';

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final hasQuery = _liveQuery.trim().isNotEmpty;
    final liveMatches = hasQuery
        ? widget.appController.instantSearch(_liveQuery, limit: 4)
        : const <SearchMatch>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          textInputAction: TextInputAction.search,
          onChanged: (val) => setState(() => _liveQuery = val),
          onSubmitted: (val) {
            setState(() => _liveQuery = '');
            widget.onSubmit(val);
          },
          decoration: InputDecoration(
            hintText:
                'Instant search: "opposite of calm", "ancent", or synonym...',
            prefixIcon: Icon(
              Icons.auto_awesome_rounded,
              color: oppor.wordAccent,
            ),
            suffixIcon: hasQuery
                ? IconButton(
                    tooltip: 'Clear',
                    onPressed: () {
                      widget.controller.clear();
                      setState(() => _liveQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded, size: 19),
                  )
                : Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: IconButton.filledTonal(
                      tooltip: 'Search library',
                      onPressed: () => widget.onSubmit(widget.controller.text),
                      style: IconButton.styleFrom(
                        backgroundColor: oppor.wordContainer,
                        foregroundColor: oppor.wordAccent,
                        minimumSize: const Size(38, 38),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    ),
                  ),
          ),
        ),

        // Instant live results card right on the Home Dashboard
        AnimatedSwitcher(
          duration: AppConstants.fastDuration,
          child: hasQuery
              ? Padding(
                  key: const ValueKey<String>('instant-results'),
                  padding: const EdgeInsets.only(top: AppConstants.spaceXs),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusLg),
                      side: BorderSide(
                        color: oppor.wordAccent.withValues(alpha: 0.35),
                        width: 1.3,
                      ),
                    ),
                    child: liveMatches.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  color: context.colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: AppConstants.spaceSm),
                                Expanded(
                                  child: Text(
                                    'No instant match for "$_liveQuery".',
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              for (var i = 0; i < liveMatches.length; i++) ...[
                                Builder(
                                  builder: (context) {
                                    final m = liveMatches[i];
                                    return ListTile(
                                      dense: true,
                                      leading: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: oppor.wordContainer,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Icon(
                                          m.isFuzzy
                                              ? Icons.spellcheck_rounded
                                              : Icons.compare_arrows_rounded,
                                          size: 18,
                                          color: oppor.wordAccent,
                                        ),
                                      ),
                                      title: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 5,
                                        children: [
                                          Text(
                                            m.spotlightQueryWord,
                                            style: context.textTheme.titleSmall
                                                ?.copyWith(
                                              color: oppor.wordAccent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 14,
                                          ),
                                          Text(
                                            m.spotlightAnswerWord,
                                            style: context.textTheme.titleSmall
                                                ?.copyWith(
                                              color: oppor.oppositeAccent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      subtitle: Text(
                                        m.pair.wordDefinition,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: oppor.successContainer,
                                          borderRadius: BorderRadius.circular(
                                            AppConstants.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          m.matchType.label,
                                          style: context.textTheme.labelSmall
                                              ?.copyWith(
                                            color: oppor.success,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      onTap: () {
                                        final q = _liveQuery;
                                        widget.controller.clear();
                                        setState(() => _liveQuery = '');
                                        FocusScope.of(context).unfocus();
                                        widget.appController
                                            .addRecentSearch(q);
                                        showWordDetailScreen(
                                          context: context,
                                          controller: widget.appController,
                                          pair: m.pair,
                                          sequence: liveMatches
                                              .map((e) => e.pair)
                                              .toList(),
                                        );
                                      },
                                    );
                                  },
                                ),
                                if (i < liveMatches.length - 1)
                                  const Divider(indent: 58),
                              ],
                              const Divider(),
                              InkWell(
                                onTap: () {
                                  final q = _liveQuery;
                                  setState(() => _liveQuery = '');
                                  widget.onSubmit(q);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Open full Smart Search results →',
                                      style:
                                          context.textTheme.labelLarge?.copyWith(
                                        color: oppor.wordAccent,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                )
              : Padding(
                  key: const ValueKey<String>('trending-chips'),
                  padding: const EdgeInsets.only(top: AppConstants.spaceXs),
                  child: SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Center(
                            child: Text(
                              'Trending:',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        for (final term in widget.trendingQueries)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              label: Text(term),
                              visualDensity: VisualDensity.compact,
                              labelStyle: context.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              onPressed: () => widget.onPickTrending(term),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ProgressHeroCard extends StatelessWidget {
  const _ProgressHeroCard({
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
    final masteryPct = (stats.masteryProgress * 100).round();

    return Container(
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
            color: oppor.heroStart.withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle ambient warm highlight orb
          Positioned(
            top: -50,
            right: -30,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: <Color>[
                      const Color(0xFFFF9B84).withValues(alpha: 0.28),
                      const Color(0xFFFF9B84).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final ring = ProgressRing(
                      progress: stats.dailyProgress,
                      size: 92,
                      strokeWidth: 8.5,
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
                              fontWeight: FontWeight.w900,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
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
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Text(
                                goalReached
                                    ? 'DAILY GOAL REACHED'
                                    : 'YOUR PROGRESS',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ),
                            if (stats.streakDays > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF8A6B)
                                      .withValues(alpha: 0.28),
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusPill,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 13,
                                      color: Color(0xFFFFD1B3),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '${stats.streakDays}d streak',
                                      style: context.textTheme.labelSmall
                                          ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        Text(
                          goalReached
                              ? 'Outstanding focus today!'
                              : 'Keep building word mastery',
                          style: context.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          goalReached
                              ? 'Lock in your streak with a quick practice quiz.'
                              : 'Review ${stats.dailyGoal - stats.reviewedToday} more ${stats.dailyGoal - stats.reviewedToday == 1 ? 'pair' : 'pairs'} to hit today\'s goal.',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                      ],
                    );

                    if (constraints.maxWidth >= 420) {
                      return Row(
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
                const SizedBox(height: AppConstants.spaceMd),

                // Overall mastery linear progress bar
                Row(
                  children: [
                    Text(
                      'Overall mastery',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${stats.masteredCount} of ${stats.totalPairs} pairs ($masteryPct%)',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  child: LinearProgressIndicator(
                    value: stats.masteryProgress,
                    minHeight: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF7CEBC5),
                    ),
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
                        minimumSize: const Size(0, 44),
                      ),
                      icon: const Icon(Icons.style_rounded, size: 18),
                      label: const Text('Resume Flashcards'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onStartQuiz,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      icon: const Icon(Icons.quiz_outlined, size: 18),
                      label: const Text('Start Quiz'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyWordSpotlightCard extends StatelessWidget {
  const _DailyWordSpotlightCard({
    required this.pair,
    required this.isTodayPick,
    required this.isSaved,
    required this.isMastered,
    required this.onToggleSaved,
    required this.onToggleMastered,
    required this.onSpeakPair,
    required this.onNextPair,
    required this.onResetToday,
    required this.onOpen,
  });

  final OppositePair pair;
  final bool isTodayPick;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onToggleSaved;
  final VoidCallback onToggleMastered;
  final VoidCallback onSpeakPair;
  final VoidCallback onNextPair;
  final VoidCallback onResetToday;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final exampleStyle = context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface,
          height: 1.42,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: oppor.wordContainer,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 13,
                          color: oppor.wordAccent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isTodayPick ? 'TODAY' : 'BONUS PICK',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: oppor.wordAccent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceXs),
                  DifficultyBadge(level: pair.difficulty, compact: true),
                  const SizedBox(width: AppConstants.spaceXs),
                  Expanded(
                    child: Text(
                      '${pair.category.label} • ${pair.partOfSpeech.abbreviation}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hear pronunciation',
                    visualDensity: VisualDensity.compact,
                    onPressed: onSpeakPair,
                    icon: Icon(
                      Icons.volume_up_outlined,
                      size: 20,
                      color: oppor.wordAccent,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Show another opposite pair',
                    visualDensity: VisualDensity.compact,
                    onPressed: onNextPair,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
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
              WordComparisonBanner(pair: pair),
              const SizedBox(height: AppConstants.spaceMd),

              // Meanings section (both word & opposite)
              Text(
                'MEANINGS',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wordMeaning = Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: oppor.wordContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      border: Border.all(
                        color: oppor.wordAccent.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.word,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: oppor.wordAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pair.wordDefinition,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurface,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                  final oppMeaning = Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: oppor.oppositeContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      border: Border.all(
                        color: oppor.oppositeAccent.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pair.opposite,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: oppor.oppositeAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pair.oppositeDefinition,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurface,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );

                  if (constraints.maxWidth >= 560) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: wordMeaning),
                        const SizedBox(width: AppConstants.spaceXs),
                        Expanded(child: oppMeaning),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      wordMeaning,
                      const SizedBox(height: AppConstants.spaceXs),
                      oppMeaning,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppConstants.spaceMd),

              // Example Sentences section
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
                    Text(
                      'EXAMPLE SENTENCES',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      buildHighlightedSentence(
                        text: '"${pair.wordExample}"',
                        target: pair.word,
                        baseStyle: exampleStyle,
                        highlightStyle: exampleStyle.copyWith(
                          color: oppor.wordAccent,
                          fontWeight: FontWeight.w800,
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
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),

              // Usage tip + actions row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.tips_and_updates_outlined,
                      size: 16,
                      color: oppor.warning,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      pair.usageTip,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Row(
                children: [
                  if (!isTodayPick)
                    TextButton.icon(
                      onPressed: onResetToday,
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.today_rounded, size: 16),
                      label: const Text('Today'),
                    ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: onToggleMastered,
                    style: TextButton.styleFrom(
                      foregroundColor:
                          isMastered ? oppor.success : oppor.wordAccent,
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      isMastered
                          ? Icons.verified_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 16,
                    ),
                    label: Text(isMastered ? 'Mastered' : 'Mark done'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: context.colors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryMasteryCard extends StatelessWidget {
  const _CategoryMasteryCard({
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
    final pct = (progress * 100).round();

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
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.icon, color: accentColor, size: 21),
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
                          '$mastered / $total mastered',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                    ),
                    child: Text(
                      '$pct%',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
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

class _LearningLevelCard extends StatelessWidget {
  const _LearningLevelCard({
    required this.level,
    required this.total,
    required this.mastered,
    required this.accentColor,
    required this.onStudy,
    required this.onFlashcards,
    required this.onQuiz,
  });

  final DifficultyLevel level;
  final int total;
  final int mastered;
  final Color accentColor;
  final VoidCallback onStudy;
  final VoidCallback onFlashcards;
  final VoidCallback onQuiz;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : mastered / total;
    final pct = (progress * 100).round();

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        side: BorderSide(color: accentColor.withValues(alpha: 0.28)),
      ),
      child: InkWell(
        onTap: onStudy,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(level.icon, color: accentColor, size: 22),
                  ),
                  const SizedBox(width: AppConstants.spaceSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                level.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Text(
                                level.cefrBand,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$mastered / $total pairs mastered',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w900,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceXs),
              Text(
                level.learningFocus,
                maxLines: 2,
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
              const SizedBox(height: AppConstants.spaceSm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onStudy,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        foregroundColor: accentColor,
                        side: BorderSide(
                          color: accentColor.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Text('Study'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: onFlashcards,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: accentColor.withValues(alpha: 0.14),
                        foregroundColor: accentColor,
                      ),
                      child: const Text('Cards'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      onPressed: onQuiz,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: accentColor,
                        foregroundColor:
                            Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF0E121B)
                                : Colors.white,
                      ),
                      child: const Text('Quiz'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

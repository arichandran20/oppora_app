import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_visuals.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/opposite_pair_card.dart';
import 'word_detail_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.controller});

  final OpporController controller;

  void _openSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SettingsSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedPairs = controller.savedPairs;
    final masteredPairs = controller.masteredPairs;
    final history = controller.quizHistory;
    final oppor = context.opporColors;

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: ResponsiveContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceMd,
                  AppConstants.spaceMd,
                  AppConstants.spaceXs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Library',
                            style: context.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Revisit saved pairs, mastered words & quiz history',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Settings',
                      onPressed: () => _openSettingsSheet(context),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceLg,
                ),
                child: TabBar(
                  dividerColor: oppor.cardBorder,
                  indicatorColor: oppor.wordAccent,
                  labelColor: oppor.wordAccent,
                  unselectedLabelColor: context.colors.onSurfaceVariant,
                  tabs: [
                    Tab(text: 'Saved (${savedPairs.length})'),
                    Tab(text: 'Mastered (${masteredPairs.length})'),
                    Tab(text: 'History (${history.length})'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Saved tab
                    savedPairs.isEmpty
                        ? EmptyStateView(
                            icon: Icons.bookmark_outline_rounded,
                            title: 'No saved pairs yet',
                            message:
                                'Tap the bookmark icon on any opposite word pair to revisit it here anytime.',
                            actionLabel: 'Explore Words',
                            onAction: () => controller.setTab(1),
                          )
                        : ListView(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.tonalIcon(
                                      onPressed: () => controller.openFlashcards(
                                        filter: FlashcardDeckFilter.saved,
                                      ),
                                      icon: const Icon(
                                        Icons.style_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Study Saved'),
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.spaceSm),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: controller.openQuizTab,
                                      icon: const Icon(
                                        Icons.quiz_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Quiz Hub'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppConstants.spaceMd),
                              for (final pair in savedPairs) ...[
                                OppositePairCard(
                                  pair: pair,
                                  isSaved: true,
                                  isMastered: controller.isMastered(pair.id),
                                  onToggleSaved: () =>
                                      controller.toggleSaved(pair.id),
                                  onTap: () => showWordDetailScreen(
                                    context: context,
                                    controller: controller,
                                    pair: pair,
                                    sequence: savedPairs,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceSm),
                              ],
                            ],
                          ),

                    // Mastered tab
                    masteredPairs.isEmpty
                        ? EmptyStateView(
                            icon: Icons.verified_outlined,
                            title: 'Start building mastery',
                            message:
                                'Mark pairs as mastered inside Flashcards or Word Detail to track your progress.',
                            actionLabel: 'Open Flashcards',
                            onAction: () => controller.openFlashcards(),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            itemCount: masteredPairs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spaceSm),
                            itemBuilder: (context, index) {
                              final pair = masteredPairs[index];
                              return OppositePairCard(
                                pair: pair,
                                isSaved: controller.isSaved(pair.id),
                                isMastered: true,
                                onToggleSaved: () =>
                                    controller.toggleSaved(pair.id),
                                onTap: () => showWordDetailScreen(
                                  context: context,
                                  controller: controller,
                                  pair: pair,
                                  sequence: masteredPairs,
                                ),
                              );
                            },
                          ),

                    // Quiz history tab
                    history.isEmpty
                        ? EmptyStateView(
                            icon: Icons.history_rounded,
                            title: 'No quizzes completed yet',
                            message:
                                'Complete a practice quiz to see your score history and accuracy trend here.',
                            actionLabel: 'Start Quiz',
                            onAction: controller.openQuizTab,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            itemCount: history.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spaceSm),
                            itemBuilder: (context, index) {
                              final item = history[index];
                              final strong = item.percentage >= 75;
                              final mid =
                                  item.percentage >= 50 && item.percentage < 75;
                              final fg = strong
                                  ? oppor.success
                                  : mid
                                      ? oppor.warning
                                      : oppor.oppositeAccent;
                              final bg = strong
                                  ? oppor.successContainer
                                  : mid
                                      ? oppor.warningContainer
                                      : oppor.oppositeContainer;

                              return Card(
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.spaceMd,
                                    vertical: AppConstants.spaceXs,
                                  ),
                                  leading: Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(item.mode.icon, color: fg),
                                  ),
                                  title: Text(
                                    item.mode.label,
                                    style:
                                        context.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${item.categoryFilter ?? 'All categories'}  •  ${formatShortDate(item.completedAt)}',
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      '${item.correctCount}/${item.totalCount}  ${item.percentage}%',
                                      style: context.textTheme.labelMedium
                                          ?.copyWith(
                                        color: fg,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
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

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.controller});

  final OpporController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final oppor = context.opporColors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceLg,
              0,
              AppConstants.spaceLg,
              AppConstants.spaceLg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferences',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (controller.currentUser != null) ...[
                  const SizedBox(height: AppConstants.spaceMd),
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: oppor.wordContainer.withValues(alpha: 0.65),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusMd),
                      border: Border.all(
                        color: oppor.wordAccent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: oppor.wordAccent,
                          foregroundColor: Colors.white,
                          child: Text(
                            controller.currentUser!.initials,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                controller.currentUser!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                controller.currentUser!.isGuest
                                    ? 'Guest session (offline)'
                                    : controller.currentUser!.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.signOut();
                          },
                          child: Text(
                            controller.currentUser!.isGuest
                                ? 'Sign In'
                                : 'Sign Out',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  'Appearance',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined, size: 18),
                        label: Text('System'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined, size: 18),
                        label: Text('Light'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined, size: 18),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: <ThemeMode>{controller.themeMode},
                    onSelectionChanged: (set) =>
                        controller.setThemeMode(set.first),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Row(
                  children: [
                    Text(
                      'Daily Study Goal',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${controller.dailyGoal} pairs / day',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: oppor.wordAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: controller.dailyGoal.toDouble(),
                  min: 3,
                  max: 25,
                  divisions: 22,
                  label: '${controller.dailyGoal}',
                  onChanged: (val) => controller.setDailyGoal(val.round()),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.waving_hand_outlined,
                    color: oppor.wordAccent,
                  ),
                  title: const Text('Replay Welcome Tour'),
                  subtitle: const Text('View the 3-step learning introduction'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.replayOnboarding();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline_rounded, color: oppor.wordAccent),
                  title: const Text('${AppConstants.appName} v${AppConstants.appVersion}'),
                  subtitle: Text(
                    '${controller.allPairs.length} curated pairs • Offline-first storage',
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmReset(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: oppor.danger,
                      side: BorderSide(color: oppor.danger.withValues(alpha: 0.45)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Reset Learning Progress'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This will clear saved pairs, mastered words, quiz history, and your study streak on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.opporColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.resetAllProgress();
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('All learning progress has been reset.')),
          );
      }
    }
  }
}

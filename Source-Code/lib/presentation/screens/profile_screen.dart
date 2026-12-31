import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/achievement.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/progress_ring.dart';
import 'admin_dashboard_screen.dart';
import 'leaderboard_screen.dart';

Future<void> showProfileScreen({
  required BuildContext context,
  required OpporController controller,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => ProfileScreen(controller: controller),
    ),
  );
}

/// Complete learner profile screen displaying username, learning progress,
/// quiz scores, achievements, daily reminder settings, color theme switcher,
/// offline database status, Leaderboard link, and Admin Dashboard access.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final OpporController controller;

  Future<void> _editNameDialog(BuildContext context) async {
    final textController = TextEditingController(
      text: controller.currentUser?.isGuest == true
          ? ''
          : (controller.currentUser?.name ?? ''),
    );
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update display name'),
        content: TextField(
          controller: textController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Username',
            hintText: 'Enter your name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(textController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (updated != null && updated.length >= 2) {
      await controller.updateUserName(updated);
      if (context.mounted) {
        showInteractiveFeedback(
          context,
          message: 'Display name updated to $updated',
          isSuccess: true,
        );
      }
    }
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final current = controller.reminderSettings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    controller.updateReminderSettings(
      current.copyWith(hour: picked.hour, minute: picked.minute),
    );
    if (context.mounted) {
      showInteractiveFeedback(
        context,
        message: 'Daily reminder set for ${controller.reminderSettings.formattedTime}',
        isSuccess: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final oppor = context.opporColors;
        final stats = controller.stats;
        final user = controller.currentUser;
        final achievements = controller.achievements;
        final unlockedCount = controller.unlockedAchievementCount;
        final reminder = controller.reminderSettings;
        final bestPct = controller.bestQuizPercentage;
        final totalXp = controller.totalXp;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile & Settings'),
            actions: [
              IconButton(
                tooltip: 'Edit username',
                onPressed: () => _editNameDialog(context),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContent(
              maxWidth: 820,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceXs,
                  AppConstants.spaceLg,
                  AppConstants.space2xl,
                ),
                children: [
                  // ── 1. Profile Identity Hero ─────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceLg),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[oppor.heroStart, oppor.heroEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusXl),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: oppor.heroStart.withValues(alpha: 0.24),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          foregroundColor: Colors.white,
                          child: Text(
                            user?.initials ?? 'OP',
                            style: context.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Guest Learner',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.isGuest == false
                                    ? user!.email
                                    : 'Offline Guest Account',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.82),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _ProfileHeroChip(
                                    icon: Icons.bolt_rounded,
                                    label: '$totalXp XP',
                                  ),
                                  _ProfileHeroChip(
                                    icon: Icons.emoji_events_rounded,
                                    label:
                                        '$unlockedCount/${achievements.length} badges',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ProgressRing(
                          progress: stats.masteryProgress,
                          size: 68,
                          strokeWidth: 6.5,
                          activeColor: const Color(0xFF7CEBC5),
                          trackColor: Colors.white.withValues(alpha: 0.22),
                          child: Text(
                            '${(stats.masteryProgress * 100).round()}%',
                            style: context.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // ── 2. Learning Progress & Scores Grid ───────────────────
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 560 ? 4 : 2;
                      const spacing = AppConstants.spaceSm;
                      final w =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      final items = <Widget>[
                        _MiniProfileStat(
                          value: '${stats.masteredCount}/${stats.totalPairs}',
                          label: 'Mastered',
                          color: oppor.success,
                          bg: oppor.successContainer,
                        ),
                        _MiniProfileStat(
                          value: '${stats.quizzesTaken}',
                          label: 'Quizzes',
                          color: oppor.wordAccent,
                          bg: oppor.wordContainer,
                        ),
                        _MiniProfileStat(
                          value: '$bestPct%',
                          label: 'Best Score',
                          color: oppor.oppositeAccent,
                          bg: oppor.oppositeContainer,
                        ),
                        _MiniProfileStat(
                          value: '${stats.streakDays}d',
                          label: 'Streak',
                          color: oppor.warning,
                          bg: oppor.warningContainer,
                        ),
                      ];

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final item in items)
                            SizedBox(width: w, child: item),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Quick links to Leaderboard & Admin Dashboard
                  Row(
                    children: [
                      Expanded(
                        child: PressableScale(
                          onTap: () => showLeaderboardScreen(
                            context: context,
                            controller: controller,
                          ),
                          child: Card(
                            color: oppor.warningContainer.withValues(alpha: 0.6),
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(AppConstants.spaceMd),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.leaderboard_rounded,
                                    color: oppor.warning,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Leaderboard',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: PressableScale(
                          onTap: () => showAdminDashboardScreen(
                            context: context,
                            controller: controller,
                          ),
                          child: Card(
                            color: oppor.wordContainer.withValues(alpha: 0.65),
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(AppConstants.spaceMd),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.admin_panel_settings_rounded,
                                    color: oppor.wordAccent,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Admin CMS',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceXl),

                  // ── 3. Achievements Grid ─────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Achievements',
                          style: context.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '$unlockedCount / ${achievements.length} unlocked',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: oppor.success,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 620 ? 2 : 1;
                      const spacing = AppConstants.spaceSm;
                      final w =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          for (final badge in achievements)
                            SizedBox(
                              width: w,
                              child: _AchievementTile(achievement: badge),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceXl),

                  // ── 4. Light/Dark Mode & Attractive Color Themes ─────────
                  Text(
                    'Appearance & Color Themes',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<ThemeMode>(
                              segments: const [
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.system,
                                  icon: Icon(
                                    Icons.brightness_auto_outlined,
                                    size: 17,
                                  ),
                                  label: Text('System'),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.light,
                                  icon: Icon(
                                    Icons.light_mode_outlined,
                                    size: 17,
                                  ),
                                  label: Text('Light'),
                                ),
                                ButtonSegment<ThemeMode>(
                                  value: ThemeMode.dark,
                                  icon: Icon(
                                    Icons.dark_mode_outlined,
                                    size: 17,
                                  ),
                                  label: Text('Dark'),
                                ),
                              ],
                              selected: <ThemeMode>{controller.themeMode},
                              onSelectionChanged: (set) =>
                                  controller.setThemeMode(set.first),
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceMd),
                          Text(
                            'Color Palette',
                            style: context.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spaceXs),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final palette in AppColorPalette.values)
                                _PaletteSwatchChip(
                                  palette: palette,
                                  selected:
                                      controller.colorPalette == palette,
                                  onTap: () =>
                                      controller.setColorPalette(palette),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),

                  // ── 5. Daily Reminders & Motivational Notifications ──────
                  Text(
                    'Daily Reminders & Motivation',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: reminder.enabled,
                          onChanged: (val) => controller.updateReminderSettings(
                            reminder.copyWith(enabled: val),
                          ),
                          secondary: Icon(
                            Icons.notifications_active_outlined,
                            color: oppor.wordAccent,
                          ),
                          title: const Text('Daily study reminder'),
                          subtitle: Text(
                            reminder.enabled
                                ? 'Scheduled at ${reminder.formattedTime}'
                                : 'Paused',
                          ),
                        ),
                        if (reminder.enabled) ...[
                          const Divider(indent: 56),
                          ListTile(
                            leading: Icon(
                              Icons.schedule_rounded,
                              color: oppor.oppositeAccent,
                            ),
                            title: const Text('Reminder time'),
                            subtitle: Text(reminder.formattedTime),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => _pickReminderTime(context),
                          ),
                        ],
                        const Divider(indent: 56),
                        SwitchListTile(
                          value: reminder.motivationalEnabled,
                          onChanged: (val) => controller.updateReminderSettings(
                            reminder.copyWith(motivationalEnabled: val),
                          ),
                          secondary: Icon(
                            Icons.auto_awesome_outlined,
                            color: oppor.success,
                          ),
                          title: const Text('Motivational nudges'),
                          subtitle: const Text(
                            'Show daily encouragement banner on Home',
                          ),
                        ),
                        const Divider(indent: 56),
                        SwitchListTile(
                          value: reminder.streakGuardEnabled,
                          onChanged: (val) => controller.updateReminderSettings(
                            reminder.copyWith(streakGuardEnabled: val),
                          ),
                          secondary: Icon(
                            Icons.local_fire_department_outlined,
                            color: oppor.warning,
                          ),
                          title: const Text('Streak protection alert'),
                          subtitle: const Text(
                            'Warn when today’s daily goal is still incomplete',
                          ),
                        ),
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => showInteractiveFeedback(
                                context,
                                message: controller.todayMotivationQuote,
                                duration: const Duration(seconds: 4),
                              ),
                              icon: const Icon(
                                Icons.notifications_outlined,
                                size: 18,
                              ),
                              label: const Text('Preview Motivation Notification'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),

                  // ── 6. Audio Accent & Offline Database Status ────────────
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.record_voice_over_outlined,
                            color: oppor.wordAccent,
                          ),
                          title: const Text('Pronunciation Accent (TTS)'),
                          subtitle: Text(controller.speechAccent.label),
                          trailing: ActionChip(
                            label: Text(controller.speechAccent.shortLabel),
                            onPressed: () => controller.setSpeechAccent(
                              controller.speechAccent == SpeechAccent.us
                                  ? SpeechAccent.uk
                                  : SpeechAccent.us,
                            ),
                          ),
                        ),
                        const Divider(indent: 56),
                        ListTile(
                          leading: Icon(
                            Icons.storage_rounded,
                            color: oppor.success,
                          ),
                          title: const Text('Offline Local Database'),
                          subtitle: Text(
                            'Schema v${controller.dbSchemaVersion} • ${controller.allPairs.length} pairs • ${controller.customQuestions.length} custom Qs',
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
                              'OFFLINE READY',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Sign Out / Replay Tour
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.replayOnboarding();
                          },
                          icon: const Icon(
                            Icons.waving_hand_outlined,
                            size: 18,
                          ),
                          label: const Text('Welcome Tour'),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.signOut();
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: oppor.danger,
                            side: BorderSide(
                              color: oppor.danger.withValues(alpha: 0.45),
                            ),
                          ),
                          icon: const Icon(Icons.logout_rounded, size: 18),
                          label: Text(
                            user?.isGuest == true ? 'Sign In' : 'Sign Out',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeroChip extends StatelessWidget {
  const _ProfileHeroChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFFFFD86B)),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProfileStat extends StatelessWidget {
  const _MiniProfileStat({
    required this.value,
    required this.label,
    required this.color,
    required this.bg,
  });

  final String value;
  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: bg.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spaceSm,
          vertical: AppConstants.spaceMd,
        ),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final unlocked = achievement.isUnlocked;
    final color = unlocked ? oppor.success : context.colors.onSurfaceVariant;

    return Card(
      color: unlocked
          ? oppor.successContainer.withValues(alpha: 0.45)
          : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        side: BorderSide(
          color: unlocked ? oppor.success.withValues(alpha: 0.4) : oppor.cardBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: unlocked
                    ? oppor.success
                    : context.colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                unlocked
                    ? Icons.emoji_events_rounded
                    : Icons.lock_outline_rounded,
                color: unlocked ? Colors.white : color,
                size: 22,
              ),
            ),
            const SizedBox(width: AppConstants.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          achievement.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '+${achievement.xpReward} XP',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: unlocked ? oppor.success : oppor.wordAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusPill),
                    child: LinearProgressIndicator(
                      value: achievement.progress,
                      minHeight: 5,
                      backgroundColor: oppor.cardBorder,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        unlocked ? oppor.success : oppor.wordAccent,
                      ),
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

class _PaletteSwatchChip extends StatelessWidget {
  const _PaletteSwatchChip({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AppColorPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Material(
      color: selected
          ? oppor.wordContainer
          : Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(
              color: selected ? palette.previewPrimary : oppor.cardBorder,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: palette.previewPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 3),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: palette.previewSecondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                palette.label,
                style: context.textTheme.labelMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.check_circle_rounded,
                  size: 15,
                  color: palette.previewPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

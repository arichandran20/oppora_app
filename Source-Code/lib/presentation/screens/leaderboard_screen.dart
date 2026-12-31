import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/achievement.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';

Future<void> showLeaderboardScreen({
  required BuildContext context,
  required OpporController controller,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => LeaderboardScreen(controller: controller),
    ),
  );
}

enum _LeaderboardSort { totalXp, accuracy }

/// Attractive rankings & quiz-score leaderboard with a top-3 podium,
/// live user XP highlighting, and XP vs Accuracy sorting.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  _LeaderboardSort _sort = _LeaderboardSort.totalXp;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final entries = widget.controller.buildLeaderboard(
          sortByAccuracy: _sort == _LeaderboardSort.accuracy,
        );
        final myRank = entries.indexWhere((e) => e.isCurrentUser) + 1;
        final myEntry = entries.firstWhere((e) => e.isCurrentUser);
        final top3 = entries.take(3).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Leaderboard'),
          ),
          body: SafeArea(
            child: ResponsiveContent(
              maxWidth: 780,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceXs,
                  AppConstants.spaceLg,
                  AppConstants.space2xl,
                ),
                children: [
                  // Current user rank summary banner
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceMd),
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
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFFD86B),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '#$myRank',
                              style: context.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                myEntry.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '${myEntry.score} XP  •  ${myEntry.accuracyPct}% accuracy  •  ${myEntry.streakDays}d streak',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.controller.openQuizTab();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: oppor.heroStart,
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: const Text('Boost'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Sort switcher
                  SegmentedButton<_LeaderboardSort>(
                    segments: const [
                      ButtonSegment<_LeaderboardSort>(
                        value: _LeaderboardSort.totalXp,
                        icon: Icon(Icons.bolt_rounded, size: 17),
                        label: Text('By Total XP'),
                      ),
                      ButtonSegment<_LeaderboardSort>(
                        value: _LeaderboardSort.accuracy,
                        icon: Icon(Icons.gps_fixed_rounded, size: 17),
                        label: Text('By Accuracy'),
                      ),
                    ],
                    selected: <_LeaderboardSort>{_sort},
                    onSelectionChanged: (set) =>
                        setState(() => _sort = set.first),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),

                  // Top-3 Podium
                  if (top3.length == 3) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _PodiumColumn(
                            rank: 2,
                            entry: top3[1],
                            height: 112,
                            medalColor: const Color(0xFFB0BEC5),
                            byAccuracy: _sort == _LeaderboardSort.accuracy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PodiumColumn(
                            rank: 1,
                            entry: top3[0],
                            height: 142,
                            medalColor: const Color(0xFFFFC845),
                            byAccuracy: _sort == _LeaderboardSort.accuracy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PodiumColumn(
                            rank: 3,
                            entry: top3[2],
                            height: 94,
                            medalColor: const Color(0xFFCD8B5B),
                            byAccuracy: _sort == _LeaderboardSort.accuracy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                  ],

                  // Full ranked list
                  Text(
                    'All Rankings',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  for (var i = 0; i < entries.length; i++) ...[
                    _RankingRowCard(
                      rank: i + 1,
                      entry: entries[i],
                      byAccuracy: _sort == _LeaderboardSort.accuracy,
                    ),
                    const SizedBox(height: AppConstants.spaceXs),
                  ],
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Note: Peer scores are offline benchmark ranks so you can track progress without internet.',
                    textAlign: TextAlign.center,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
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

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.rank,
    required this.entry,
    required this.height,
    required this.medalColor,
    required this.byAccuracy,
  });

  final int rank;
  final LeaderboardEntry entry;
  final double height;
  final Color medalColor;
  final bool byAccuracy;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final metric = byAccuracy ? '${entry.accuracyPct}%' : '${entry.score}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (rank == 1)
          const Icon(
            Icons.emoji_events_rounded,
            color: Color(0xFFFFC845),
            size: 26,
          ),
        CircleAvatar(
          radius: rank == 1 ? 26 : 22,
          backgroundColor: entry.isCurrentUser
              ? oppor.wordAccent
              : medalColor.withValues(alpha: 0.25),
          foregroundColor:
              entry.isCurrentUser ? Colors.white : context.colors.onSurface,
          child: Text(
            entry.initials,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: rank == 1 ? 16 : 13,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          entry.isCurrentUser ? 'You' : entry.name.split(' ').first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          height: height,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: entry.isCurrentUser
                ? oppor.wordContainer
                : medalColor.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppConstants.radiusLg),
              bottom: Radius.circular(AppConstants.radiusSm),
            ),
            border: Border.all(
              color: entry.isCurrentUser
                  ? oppor.wordAccent
                  : medalColor.withValues(alpha: 0.5),
              width: rank == 1 ? 1.8 : 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '#$rank',
                style: context.textTheme.titleLarge?.copyWith(
                  color: entry.isCurrentUser ? oppor.wordAccent : medalColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                metric,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                byAccuracy ? 'accuracy' : 'XP',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RankingRowCard extends StatelessWidget {
  const _RankingRowCard({
    required this.rank,
    required this.entry,
    required this.byAccuracy,
  });

  final int rank;
  final LeaderboardEntry entry;
  final bool byAccuracy;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final highlight = entry.isCurrentUser;

    return Card(
      color: highlight
          ? oppor.wordContainer.withValues(alpha: 0.7)
          : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        side: BorderSide(
          color: highlight ? oppor.wordAccent : oppor.cardBorder,
          width: highlight ? 1.6 : 1,
        ),
      ),
      child: ListTile(
        leading: SizedBox(
          width: 68,
          child: Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '$rank',
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: highlight
                        ? oppor.wordAccent
                        : context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              CircleAvatar(
                radius: 18,
                backgroundColor: highlight
                    ? oppor.wordAccent
                    : oppor.oppositeContainer.withValues(alpha: 0.7),
                foregroundColor:
                    highlight ? Colors.white : oppor.oppositeAccent,
                child: Text(
                  entry.initials,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (highlight) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: oppor.wordAccent,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: const Text(
                  'YOU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          '${entry.quizzesCompleted} quizzes • ${entry.masteredCount} mastered • ${entry.streakDays}d streak',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              byAccuracy ? '${entry.accuracyPct}%' : '${entry.score} XP',
              style: context.textTheme.labelLarge?.copyWith(
                color: highlight ? oppor.wordAccent : oppor.success,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              byAccuracy ? '${entry.score} XP' : '${entry.accuracyPct}% acc',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

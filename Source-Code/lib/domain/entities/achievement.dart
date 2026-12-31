import 'study_stats.dart';

/// Represents an unlockable learning achievement displayed on the Profile screen.
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.current,
    required this.target,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String description;
  final int current;
  final int target;
  final int xpReward;

  bool get isUnlocked => current >= target;

  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

abstract final class AchievementCalculator {
  static List<Achievement> evaluate({
    required StudyStats stats,
    required int totalScorePoints,
    required int bestQuizPercentage,
    required int studiedWordsCount,
  }) {
    return <Achievement>[
      Achievement(
        id: 'first_pair',
        title: 'First Contrast',
        description: 'Study your first opposite word pair.',
        current: studiedWordsCount.clamp(0, 1),
        target: 1,
        xpReward: 50,
      ),
      Achievement(
        id: 'master_5',
        title: 'Word Explorer',
        description: 'Master 5 opposite word pairs.',
        current: stats.masteredCount.clamp(0, 5),
        target: 5,
        xpReward: 100,
      ),
      Achievement(
        id: 'master_20',
        title: 'Contrast Builder',
        description: 'Master 20 opposite word pairs.',
        current: stats.masteredCount.clamp(0, 20),
        target: 20,
        xpReward: 250,
      ),
      Achievement(
        id: 'master_all',
        title: 'Oppora Legend',
        description: 'Master all ${stats.totalPairs} opposite pairs.',
        current: stats.masteredCount.clamp(0, stats.totalPairs),
        target: stats.totalPairs,
        xpReward: 1000,
      ),
      Achievement(
        id: 'first_quiz',
        title: 'Quiz Challenger',
        description: 'Complete your first practice quiz.',
        current: stats.quizzesTaken.clamp(0, 1),
        target: 1,
        xpReward: 80,
      ),
      Achievement(
        id: 'sharp_shooter',
        title: 'Sharp Shooter',
        description: 'Score 90% or higher on any quiz.',
        current: bestQuizPercentage.clamp(0, 90),
        target: 90,
        xpReward: 200,
      ),
      Achievement(
        id: 'streak_3',
        title: 'Consistent Learner',
        description: 'Reach a 3-day study streak.',
        current: stats.streakDays.clamp(0, 3),
        target: 3,
        xpReward: 150,
      ),
      Achievement(
        id: 'collector_10',
        title: 'Smart Collector',
        description: 'Bookmark 10 favourite pairs.',
        current: stats.savedCount.clamp(0, 10),
        target: 10,
        xpReward: 120,
      ),
    ];
  }
}

/// Leaderboard ranking entry used on the Leaderboard screen.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.initials,
    required this.score,
    required this.quizzesCompleted,
    required this.accuracyPct,
    required this.streakDays,
    required this.masteredCount,
    this.isCurrentUser = false,
  });

  final String name;
  final String initials;
  final int score;
  final int quizzesCompleted;
  final int accuracyPct;
  final int streakDays;
  final int masteredCount;
  final bool isCurrentUser;
}

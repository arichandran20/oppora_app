class StudyStats {
  const StudyStats({
    required this.totalPairs,
    required this.savedCount,
    required this.masteredCount,
    required this.reviewedToday,
    required this.dailyGoal,
    required this.streakDays,
    required this.quizzesTaken,
    required this.averageAccuracy,
  });

  final int totalPairs;
  final int savedCount;
  final int masteredCount;
  final int reviewedToday;
  final int dailyGoal;
  final int streakDays;
  final int quizzesTaken;
  final double averageAccuracy;

  double get masteryProgress => totalPairs == 0 ? 0 : masteredCount / totalPairs;

  double get dailyProgress =>
      dailyGoal <= 0 ? 0 : (reviewedToday / dailyGoal).clamp(0.0, 1.0);

  bool get isDailyGoalReached => reviewedToday >= dailyGoal;
}

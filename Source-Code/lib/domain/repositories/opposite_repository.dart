import '../entities/opposite_pair.dart';
import '../entities/quiz_result.dart';

abstract interface class OppositeRepository {
  List<OppositePair> getAllPairs();

  Future<Set<String>> loadSavedIds();
  Future<void> saveSavedIds(Set<String> ids);

  Future<Set<String>> loadMasteredIds();
  Future<void> saveMasteredIds(Set<String> ids);

  Future<List<QuizResult>> loadQuizHistory();
  Future<void> saveQuizHistory(List<QuizResult> history);

  Future<int> loadDailyGoal();
  Future<void> saveDailyGoal(int goal);

  Future<({int reviewedToday, String lastDate, int streakDays})> loadStreakState();
  Future<void> saveStreakState({
    required int reviewedToday,
    required String lastDate,
    required int streakDays,
  });

  Future<String> loadThemePreference();
  Future<void> saveThemePreference(String mode);

  Future<bool> loadOnboardingCompleted();
  Future<void> saveOnboardingCompleted(bool completed);

  Future<void> clearAllProgress();
}

import '../entities/opposite_pair.dart';
import '../entities/quiz_result.dart';
import '../entities/study_history_entry.dart';
import '../entities/user_profile.dart';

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

  Future<UserProfile?> loadCurrentUser();
  Future<void> saveCurrentUser(UserProfile? user);

  Future<List<Map<String, String>>> loadRegisteredAccounts();
  Future<void> saveRegisteredAccounts(List<Map<String, String>> accounts);

  Future<List<String>> loadRecentSearches();
  Future<void> saveRecentSearches(List<String> queries);

  Future<List<StudyHistoryEntry>> loadStudyHistory();
  Future<void> saveStudyHistory(List<StudyHistoryEntry> entries);

  Future<void> clearAllProgress();
}

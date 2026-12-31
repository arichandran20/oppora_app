import '../entities/custom_question.dart';
import '../entities/opposite_pair.dart';
import '../entities/quiz_result.dart';
import '../entities/reminder_settings.dart';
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

  Future<String> loadColorPalettePreference();
  Future<void> saveColorPalettePreference(String paletteId);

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

  Future<ReminderSettings> loadReminderSettings();
  Future<void> saveReminderSettings(ReminderSettings settings);

  // Admin / Local Database CMS tables
  Future<List<OppositePair>> loadCustomPairs();
  Future<void> saveCustomPairs(List<OppositePair> pairs);

  Future<Set<String>> loadDeletedPairIds();
  Future<void> saveDeletedPairIds(Set<String> ids);

  Future<List<CustomQuestion>> loadCustomQuestions();
  Future<void> saveCustomQuestions(List<CustomQuestion> questions);

  Future<String?> loadPinnedDailyPairId();
  Future<void> savePinnedDailyPairId(String? pairId);

  Future<List<String>> loadCustomQuotes();
  Future<void> saveCustomQuotes(List<String> quotes);

  Future<String> exportDatabaseJson();
  Future<int> getDbSchemaVersion();

  Future<void> clearAllProgress();
}

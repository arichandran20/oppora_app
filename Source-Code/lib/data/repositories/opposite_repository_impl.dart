import '../../core/constants/app_constants.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/opposite_repository.dart';
import '../datasources/opposite_words_local_data.dart';
import '../datasources/preferences_local_storage.dart';

class OppositeRepositoryImpl implements OppositeRepository {
  OppositeRepositoryImpl(this._storage);

  final PreferencesLocalStorage _storage;

  @override
  List<OppositePair> getAllPairs() => kOppositePairsDataset;

  @override
  Future<Set<String>> loadSavedIds() =>
      _storage.loadStringSet(AppConstants.keySavedIds);

  @override
  Future<void> saveSavedIds(Set<String> ids) =>
      _storage.saveStringSet(AppConstants.keySavedIds, ids);

  @override
  Future<Set<String>> loadMasteredIds() =>
      _storage.loadStringSet(AppConstants.keyMasteredIds);

  @override
  Future<void> saveMasteredIds(Set<String> ids) =>
      _storage.saveStringSet(AppConstants.keyMasteredIds, ids);

  @override
  Future<List<QuizResult>> loadQuizHistory() => _storage.loadQuizHistory();

  @override
  Future<void> saveQuizHistory(List<QuizResult> history) =>
      _storage.saveQuizHistory(history);

  @override
  Future<int> loadDailyGoal() => _storage.loadDailyGoal();

  @override
  Future<void> saveDailyGoal(int goal) => _storage.saveDailyGoal(goal);

  @override
  Future<({int reviewedToday, String lastDate, int streakDays})>
      loadStreakState() => _storage.loadStreakState();

  @override
  Future<void> saveStreakState({
    required int reviewedToday,
    required String lastDate,
    required int streakDays,
  }) =>
      _storage.saveStreakState(
        reviewedToday: reviewedToday,
        lastDate: lastDate,
        streakDays: streakDays,
      );

  @override
  Future<String> loadThemePreference() => _storage.loadThemePreference();

  @override
  Future<void> saveThemePreference(String mode) =>
      _storage.saveThemePreference(mode);

  @override
  Future<bool> loadOnboardingCompleted() => _storage.loadOnboardingCompleted();

  @override
  Future<void> saveOnboardingCompleted(bool completed) =>
      _storage.saveOnboardingCompleted(completed);

  @override
  Future<UserProfile?> loadCurrentUser() => _storage.loadCurrentUser();

  @override
  Future<void> saveCurrentUser(UserProfile? user) =>
      _storage.saveCurrentUser(user);

  @override
  Future<List<Map<String, String>>> loadRegisteredAccounts() =>
      _storage.loadRegisteredAccounts();

  @override
  Future<void> saveRegisteredAccounts(List<Map<String, String>> accounts) =>
      _storage.saveRegisteredAccounts(accounts);

  @override
  Future<List<String>> loadRecentSearches() => _storage.loadRecentSearches();

  @override
  Future<void> saveRecentSearches(List<String> queries) =>
      _storage.saveRecentSearches(queries);

  @override
  Future<List<StudyHistoryEntry>> loadStudyHistory() =>
      _storage.loadStudyHistory();

  @override
  Future<void> saveStudyHistory(List<StudyHistoryEntry> entries) =>
      _storage.saveStudyHistory(entries);

  @override
  Future<void> clearAllProgress() => _storage.clearAllProgress();
}

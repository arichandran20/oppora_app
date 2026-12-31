import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/quiz_result.dart';

/// Offline key-value storage wrapper around [SharedPreferences].
class PreferencesLocalStorage {
  PreferencesLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesLocalStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesLocalStorage(prefs);
  }

  Future<Set<String>> loadStringSet(String key) async {
    final list = _prefs.getStringList(key);
    return list == null ? <String>{} : list.toSet();
  }

  Future<void> saveStringSet(String key, Set<String> values) async {
    await _prefs.setStringList(key, values.toList()..sort());
  }

  Future<List<QuizResult>> loadQuizHistory() async {
    final rawList = _prefs.getStringList(AppConstants.keyQuizHistory);
    if (rawList == null) return <QuizResult>[];

    final results = <QuizResult>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        results.add(QuizResult.fromJson(decoded));
      } catch (_) {
        // Ignore malformed legacy entries gracefully.
      }
    }
    return results;
  }

  Future<void> saveQuizHistory(List<QuizResult> history) async {
    final encoded = history
        .take(AppConstants.maxQuizHistoryItems)
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    await _prefs.setStringList(AppConstants.keyQuizHistory, encoded);
  }

  Future<int> loadDailyGoal() async {
    return _prefs.getInt(AppConstants.keyDailyGoal) ??
        AppConstants.defaultDailyGoal;
  }

  Future<void> saveDailyGoal(int goal) async {
    await _prefs.setInt(AppConstants.keyDailyGoal, goal);
  }

  Future<({int reviewedToday, String lastDate, int streakDays})>
      loadStreakState() async {
    return (
      reviewedToday: _prefs.getInt(AppConstants.keyReviewedToday) ?? 0,
      lastDate: _prefs.getString(AppConstants.keyLastStudyDate) ?? '',
      streakDays: _prefs.getInt(AppConstants.keyStreakDays) ?? 0,
    );
  }

  Future<void> saveStreakState({
    required int reviewedToday,
    required String lastDate,
    required int streakDays,
  }) async {
    await Future.wait(<Future<bool>>[
      _prefs.setInt(AppConstants.keyReviewedToday, reviewedToday),
      _prefs.setString(AppConstants.keyLastStudyDate, lastDate),
      _prefs.setInt(AppConstants.keyStreakDays, streakDays),
    ]);
  }

  Future<String> loadThemePreference() async {
    return _prefs.getString(AppConstants.keyThemeMode) ?? 'system';
  }

  Future<void> saveThemePreference(String mode) async {
    await _prefs.setString(AppConstants.keyThemeMode, mode);
  }

  Future<bool> loadOnboardingCompleted() async {
    return _prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;
  }

  Future<void> saveOnboardingCompleted(bool completed) async {
    await _prefs.setBool(AppConstants.keyOnboardingCompleted, completed);
  }

  Future<void> clearAllProgress() async {
    await Future.wait(<Future<bool>>[
      _prefs.remove(AppConstants.keySavedIds),
      _prefs.remove(AppConstants.keyMasteredIds),
      _prefs.remove(AppConstants.keyQuizHistory),
      _prefs.remove(AppConstants.keyReviewedToday),
      _prefs.remove(AppConstants.keyLastStudyDate),
      _prefs.remove(AppConstants.keyStreakDays),
    ]);
  }
}

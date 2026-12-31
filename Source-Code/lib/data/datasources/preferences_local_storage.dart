import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/custom_question.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/reminder_settings.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/user_profile.dart';

/// Cross-platform offline local database layer backed by [SharedPreferences].
///
/// Organizes all learning records into versioned JSON tables (pairs, custom
/// questions, saved/mastered sets, study history, quiz results, reminders,
/// user profiles, and theme preferences) so OPPOR works 100% without internet
/// on Android, Web, Windows, iOS, and headless tests.
class PreferencesLocalStorage {
  PreferencesLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesLocalStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesLocalStorage(prefs);
    await storage._runMigrationsIfNeeded();
    return storage;
  }

  Future<void> _runMigrationsIfNeeded() async {
    final version = _prefs.getInt(AppConstants.keyDbSchemaVersion) ?? 0;
    if (version < AppConstants.localDbSchemaVersion) {
      await _prefs.setInt(
        AppConstants.keyDbSchemaVersion,
        AppConstants.localDbSchemaVersion,
      );
    }
  }

  Future<int> getDbSchemaVersion() async {
    return _prefs.getInt(AppConstants.keyDbSchemaVersion) ??
        AppConstants.localDbSchemaVersion;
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

  Future<String> loadColorPalettePreference() async {
    return _prefs.getString(AppConstants.keyColorPalette) ?? 'indigo';
  }

  Future<void> saveColorPalettePreference(String paletteId) async {
    await _prefs.setString(AppConstants.keyColorPalette, paletteId);
  }

  Future<bool> loadOnboardingCompleted() async {
    return _prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;
  }

  Future<void> saveOnboardingCompleted(bool completed) async {
    await _prefs.setBool(AppConstants.keyOnboardingCompleted, completed);
  }

  Future<UserProfile?> loadCurrentUser() async {
    final raw = _prefs.getString(AppConstants.keyCurrentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUser(UserProfile? user) async {
    if (user == null) {
      await _prefs.remove(AppConstants.keyCurrentUser);
      return;
    }
    await _prefs.setString(
      AppConstants.keyCurrentUser,
      jsonEncode(user.toJson()),
    );
  }

  Future<List<Map<String, String>>> loadRegisteredAccounts() async {
    final rawList = _prefs.getStringList(AppConstants.keyRegisteredAccounts);
    if (rawList == null) return <Map<String, String>>[];

    final accounts = <Map<String, String>>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        accounts.add(
          decoded.map((k, v) => MapEntry<String, String>(k, v.toString())),
        );
      } catch (_) {
        // Ignore malformed local account entries gracefully.
      }
    }
    return accounts;
  }

  Future<void> saveRegisteredAccounts(
    List<Map<String, String>> accounts,
  ) async {
    final encoded = accounts.map((a) => jsonEncode(a)).toList();
    await _prefs.setStringList(AppConstants.keyRegisteredAccounts, encoded);
  }

  Future<List<String>> loadRecentSearches() async {
    return _prefs.getStringList(AppConstants.keyRecentSearches) ?? <String>[];
  }

  Future<void> saveRecentSearches(List<String> queries) async {
    await _prefs.setStringList(
      AppConstants.keyRecentSearches,
      queries.take(AppConstants.maxRecentSearches).toList(),
    );
  }

  Future<List<StudyHistoryEntry>> loadStudyHistory() async {
    final rawList = _prefs.getStringList(AppConstants.keyStudyHistory);
    if (rawList == null) return <StudyHistoryEntry>[];

    final entries = <StudyHistoryEntry>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        entries.add(StudyHistoryEntry.fromJson(decoded));
      } catch (_) {
        // Ignore malformed legacy entries gracefully.
      }
    }
    return entries;
  }

  Future<void> saveStudyHistory(List<StudyHistoryEntry> entries) async {
    final encoded = entries
        .take(AppConstants.maxStudyHistoryItems)
        .map((entry) => jsonEncode(entry.toJson()))
        .toList();
    await _prefs.setStringList(AppConstants.keyStudyHistory, encoded);
  }

  Future<ReminderSettings> loadReminderSettings() async {
    final raw = _prefs.getString(AppConstants.keyReminderSettings);
    if (raw == null || raw.isEmpty) return const ReminderSettings();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ReminderSettings.fromJson(decoded);
    } catch (_) {
      return const ReminderSettings();
    }
  }

  Future<void> saveReminderSettings(ReminderSettings settings) async {
    await _prefs.setString(
      AppConstants.keyReminderSettings,
      jsonEncode(settings.toJson()),
    );
  }

  Future<List<OppositePair>> loadCustomPairs() async {
    final rawList = _prefs.getStringList(AppConstants.keyCustomPairs);
    if (rawList == null) return <OppositePair>[];

    final pairs = <OppositePair>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        pairs.add(OppositePair.fromJson(decoded));
      } catch (_) {
        // Ignore malformed entries gracefully.
      }
    }
    return pairs;
  }

  Future<void> saveCustomPairs(List<OppositePair> pairs) async {
    final encoded = pairs.map((pair) => jsonEncode(pair.toJson())).toList();
    await _prefs.setStringList(AppConstants.keyCustomPairs, encoded);
  }

  Future<List<CustomQuestion>> loadCustomQuestions() async {
    final rawList = _prefs.getStringList(AppConstants.keyCustomQuestions);
    if (rawList == null) return <CustomQuestion>[];

    final questions = <CustomQuestion>[];
    for (final raw in rawList) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        questions.add(CustomQuestion.fromJson(decoded));
      } catch (_) {
        // Ignore malformed entries gracefully.
      }
    }
    return questions;
  }

  Future<void> saveCustomQuestions(List<CustomQuestion> questions) async {
    final encoded = questions.map((q) => jsonEncode(q.toJson())).toList();
    await _prefs.setStringList(AppConstants.keyCustomQuestions, encoded);
  }

  Future<String?> loadPinnedDailyPairId() async {
    final raw = _prefs.getString(AppConstants.keyPinnedDailyPairId);
    return (raw == null || raw.isEmpty) ? null : raw;
  }

  Future<void> savePinnedDailyPairId(String? pairId) async {
    if (pairId == null || pairId.isEmpty) {
      await _prefs.remove(AppConstants.keyPinnedDailyPairId);
    } else {
      await _prefs.setString(AppConstants.keyPinnedDailyPairId, pairId);
    }
  }

  Future<List<String>> loadCustomQuotes() async {
    return _prefs.getStringList(AppConstants.keyCustomQuotes) ?? <String>[];
  }

  Future<void> saveCustomQuotes(List<String> quotes) async {
    await _prefs.setStringList(AppConstants.keyCustomQuotes, quotes);
  }

  Future<String> exportDatabaseJson() async {
    final snapshot = <String, dynamic>{
      'app': AppConstants.appName,
      'schemaVersion': await getDbSchemaVersion(),
      'exportedAt': DateTime.now().toIso8601String(),
      'savedIds': _prefs.getStringList(AppConstants.keySavedIds) ?? <String>[],
      'masteredIds':
          _prefs.getStringList(AppConstants.keyMasteredIds) ?? <String>[],
      'dailyGoal': await loadDailyGoal(),
      'streak': (await loadStreakState()).streakDays,
      'quizHistoryCount':
          (_prefs.getStringList(AppConstants.keyQuizHistory) ?? <String>[])
              .length,
      'studyHistoryCount':
          (_prefs.getStringList(AppConstants.keyStudyHistory) ?? <String>[])
              .length,
      'customPairs': (await loadCustomPairs()).map((e) => e.toJson()).toList(),
      'deletedPairIds':
          _prefs.getStringList(AppConstants.keyDeletedPairIds) ?? <String>[],
      'customQuestions':
          (await loadCustomQuestions()).map((e) => e.toJson()).toList(),
      'pinnedDailyPairId': await loadPinnedDailyPairId(),
      'reminderSettings': (await loadReminderSettings()).toJson(),
      'colorPalette': await loadColorPalettePreference(),
      'themeMode': await loadThemePreference(),
    };
    return const JsonEncoder.withIndent('  ').convert(snapshot);
  }

  Future<void> clearAllProgress() async {
    await Future.wait(<Future<bool>>[
      _prefs.remove(AppConstants.keySavedIds),
      _prefs.remove(AppConstants.keyMasteredIds),
      _prefs.remove(AppConstants.keyQuizHistory),
      _prefs.remove(AppConstants.keyStudyHistory),
      _prefs.remove(AppConstants.keyReviewedToday),
      _prefs.remove(AppConstants.keyLastStudyDate),
      _prefs.remove(AppConstants.keyStreakDays),
    ]);
  }
}

abstract final class AppConstants {
  static const String appName = 'OPPOR';
  static const String domainName = 'Oppora';
  static const String appTagline =
      'Master English opposites through examples & practice';
  static const String appVersion = '1.0.0';
  static const int localDbSchemaVersion = 2;

  // Responsive layout breakpoints (logical pixels)
  static const double compactBreakpoint = 600;
  static const double mediumBreakpoint = 960;
  static const double expandedBreakpoint = 1200;
  static const double maxContentWidth = 1160;

  // Spacing tokens
  static const double spaceXxs = 4;
  static const double spaceXs = 8;
  static const double spaceSm = 12;
  static const double spaceMd = 16;
  static const double spaceLg = 20;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  // Corner radii
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 26;
  static const double radiusPill = 999;

  // Animation durations
  static const Duration fastDuration = Duration(milliseconds: 180);
  static const Duration mediumDuration = Duration(milliseconds: 300);
  static const Duration flipDuration = Duration(milliseconds: 420);

  // Learning defaults
  static const int defaultDailyGoal = 8;
  static const int defaultQuizLength = 10;
  static const int maxQuizHistoryItems = 30;
  static const int maxRecentSearches = 8;
  static const int maxStudyHistoryItems = 50;

  // SharedPreferences / Local database table keys
  static const String keyDbSchemaVersion = 'oppor_db_schema_version';
  static const String keySavedIds = 'oppor_saved_ids_v1';
  static const String keyMasteredIds = 'oppor_mastered_ids_v1';
  static const String keyQuizHistory = 'oppor_quiz_history_v1';
  static const String keyDailyGoal = 'oppor_daily_goal_v1';
  static const String keyReviewedToday = 'oppor_reviewed_today_v1';
  static const String keyLastStudyDate = 'oppor_last_study_date_v1';
  static const String keyStreakDays = 'oppor_streak_days_v1';
  static const String keyThemeMode = 'oppor_theme_mode_v1';
  static const String keyColorPalette = 'oppor_color_palette_v1';
  static const String keyOnboardingCompleted = 'oppor_onboarding_completed_v1';
  static const String keyCurrentUser = 'oppor_current_user_v1';
  static const String keyRegisteredAccounts = 'oppor_registered_accounts_v1';
  static const String keyRecentSearches = 'oppor_recent_searches_v1';
  static const String keyStudyHistory = 'oppor_study_history_v1';
  static const String keyReminderSettings = 'oppor_reminder_settings_v1';
  static const String keyCustomPairs = 'oppor_custom_pairs_v1';
  static const String keyDeletedPairIds = 'oppor_deleted_pair_ids_v1';
  static const String keyCustomQuestions = 'oppor_custom_questions_v1';
  static const String keyPinnedDailyPairId = 'oppor_pinned_daily_pair_id_v1';
  static const String keyCustomQuotes = 'oppor_custom_quotes_v1';
}

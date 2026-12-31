import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/form_validators.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/entities/custom_question.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/reminder_settings.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/study_stats.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/word_enums.dart';
import '../../domain/repositories/opposite_repository.dart';
import '../../domain/usecases/filter_opposite_pairs.dart';
import '../../domain/usecases/generate_quiz.dart';
import '../../domain/usecases/smart_search_pairs.dart';

/// Central application state controller using [ChangeNotifier].
///
/// Manages offline persistence, word filtering, flashcard sessions, quizzes,
/// daily streaks, bookmarks, mastery tracking, and theme preferences.
class OpporController extends ChangeNotifier {
  OpporController({
    required OppositeRepository repository,
    FilterOppositePairs filterUseCase = const FilterOppositePairs(),
    GenerateQuiz generateQuizUseCase = const GenerateQuiz(),
    SmartSearchPairs smartSearchUseCase = const SmartSearchPairs(),
    SpeechService? speechService,
  })  : _repository = repository,
        _filterUseCase = filterUseCase,
        _generateQuizUseCase = generateQuizUseCase,
        _smartSearchUseCase = smartSearchUseCase,
        _speechService = speechService ?? FlutterTtsSpeechService(),
        _basePairs = List<OppositePair>.of(repository.getAllPairs()),
        _allPairs = List<OppositePair>.of(repository.getAllPairs());

  final OppositeRepository _repository;
  final FilterOppositePairs _filterUseCase;
  final GenerateQuiz _generateQuizUseCase;
  final SmartSearchPairs _smartSearchUseCase;
  final SpeechService _speechService;
  final List<OppositePair> _basePairs;
  List<OppositePair> _allPairs;

  // Admin / Local DB CMS tables
  List<OppositePair> _customPairs = <OppositePair>[];
  Set<String> _deletedPairIds = <String>{};
  List<CustomQuestion> _customQuestions = <CustomQuestion>[];
  String? _pinnedDailyPairId;
  List<String> _customQuotes = <String>[];
  int _dbSchemaVersion = AppConstants.localDbSchemaVersion;

  SpeechAccent _speechAccent = SpeechAccent.us;
  String? _currentlySpeakingText;

  bool _isInitialized = false;
  bool _onboardingCompleted = false;
  UserProfile? _currentUser;
  List<Map<String, String>> _registeredAccounts = <Map<String, String>>[];
  ThemeMode _themeMode = ThemeMode.system;
  AppColorPalette _colorPalette = AppColorPalette.indigo;
  ReminderSettings _reminderSettings = const ReminderSettings();
  int _selectedTabIndex = 0;

  // User progress state
  Set<String> _savedIds = <String>{};
  Set<String> _masteredIds = <String>{};
  List<QuizResult> _quizHistory = <QuizResult>[];
  List<StudyHistoryEntry> _studyHistory = <StudyHistoryEntry>[];
  int _dailyGoal = AppConstants.defaultDailyGoal;
  int _reviewedToday = 0;
  String _lastStudyDate = '';
  int _streakDays = 0;

  // Explore filter state
  String _searchQuery = '';
  WordCategory? _exploreCategory;
  DifficultyLevel? _exploreDifficulty;
  PartOfSpeech? _explorePos;
  PairSortOrder _sortOrder = PairSortOrder.alphabetical;
  List<String> _recentSearches = <String>[];

  // Flashcard session preferences (passed when navigating from Home/Saved)
  FlashcardDeckFilter _flashcardDeckFilter = FlashcardDeckFilter.all;
  WordCategory? _flashcardCategory;
  DifficultyLevel? _flashcardDifficulty;
  int _flashcardSessionToken = 0;

  // Quiz preset preferences (passed when launching a level/timed quiz from Home)
  DifficultyLevel? _quizPresetDifficulty;
  QuizMode? _quizPresetMode;
  bool _quizPresetTimed = false;
  bool _quizPresetSavedOnly = false;
  int _quizSessionToken = 0;

  // Getters
  bool get isInitialized => _isInitialized;
  SpeechAccent get speechAccent => _speechAccent;
  String? get currentlySpeakingText => _currentlySpeakingText;
  bool get onboardingCompleted => _onboardingCompleted;
  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  ThemeMode get themeMode => _themeMode;
  AppColorPalette get colorPalette => _colorPalette;
  ReminderSettings get reminderSettings => _reminderSettings;
  int get selectedTabIndex => _selectedTabIndex;
  int get dbSchemaVersion => _dbSchemaVersion;
  List<OppositePair> get customPairs =>
      List<OppositePair>.unmodifiable(_customPairs);
  List<CustomQuestion> get customQuestions =>
      List<CustomQuestion>.unmodifiable(_customQuestions);
  String? get pinnedDailyPairId => _pinnedDailyPairId;
  List<String> get customQuotes => List<String>.unmodifiable(_customQuotes);

  String get todayMotivationQuote =>
      MotivationalQuotes.forToday(_customQuotes);

  int get totalQuizScorePoints => _quizHistory.fold<int>(
        0,
        (sum, r) => sum + (r.isTimed ? r.scorePoints : r.correctCount * 100),
      );

  int get bestQuizPercentage => _quizHistory.isEmpty
      ? 0
      : _quizHistory
          .map((r) => r.percentage)
          .reduce((a, b) => a > b ? a : b);

  List<Achievement> get achievements => AchievementCalculator.evaluate(
        stats: stats,
        totalScorePoints: totalQuizScorePoints,
        bestQuizPercentage: bestQuizPercentage,
        studiedWordsCount: _studyHistory.length,
      );

  int get unlockedAchievementCount =>
      achievements.where((a) => a.isUnlocked).length;

  int get totalXp =>
      totalQuizScorePoints +
      (_masteredIds.length * 40) +
      (_streakDays * 25) +
      achievements
          .where((a) => a.isUnlocked)
          .fold<int>(0, (sum, a) => sum + a.xpReward);

  /// Builds ranked leaderboard combining local user progress with benchmark peers.
  List<LeaderboardEntry> buildLeaderboard({bool sortByAccuracy = false}) {
    final user = _currentUser;
    final currentName = (user != null && !user.isGuest) ? user.name : 'You';
    final currentInitials = user?.initials ?? 'YO';
    final avgPct = (stats.averageAccuracy * 100).round();

    final entries = <LeaderboardEntry>[
      LeaderboardEntry(
        name: currentName,
        initials: currentInitials,
        score: totalXp,
        quizzesCompleted: _quizHistory.length,
        accuracyPct: avgPct,
        streakDays: _streakDays,
        masteredCount: _masteredIds.length,
        isCurrentUser: true,
      ),
      const LeaderboardEntry(
        name: 'Aarav Nair',
        initials: 'AN',
        score: 2480,
        quizzesCompleted: 14,
        accuracyPct: 92,
        streakDays: 11,
        masteredCount: 44,
      ),
      const LeaderboardEntry(
        name: 'Priya Menon',
        initials: 'PM',
        score: 1940,
        quizzesCompleted: 11,
        accuracyPct: 88,
        streakDays: 8,
        masteredCount: 36,
      ),
      const LeaderboardEntry(
        name: 'Daniel Brooks',
        initials: 'DB',
        score: 1520,
        quizzesCompleted: 9,
        accuracyPct: 84,
        streakDays: 6,
        masteredCount: 28,
      ),
      const LeaderboardEntry(
        name: 'Meera Iyer',
        initials: 'MI',
        score: 1180,
        quizzesCompleted: 7,
        accuracyPct: 81,
        streakDays: 5,
        masteredCount: 21,
      ),
      const LeaderboardEntry(
        name: 'Lucas Chen',
        initials: 'LC',
        score: 790,
        quizzesCompleted: 5,
        accuracyPct: 76,
        streakDays: 3,
        masteredCount: 14,
      ),
      const LeaderboardEntry(
        name: 'Sofia Patel',
        initials: 'SP',
        score: 460,
        quizzesCompleted: 3,
        accuracyPct: 72,
        streakDays: 2,
        masteredCount: 9,
      ),
    ];

    entries.sort((a, b) {
      if (sortByAccuracy) {
        final acc = b.accuracyPct.compareTo(a.accuracyPct);
        return acc != 0 ? acc : b.score.compareTo(a.score);
      }
      final sc = b.score.compareTo(a.score);
      return sc != 0 ? sc : b.accuracyPct.compareTo(a.accuracyPct);
    });
    return entries;
  }

  List<OppositePair> get allPairs => List<OppositePair>.unmodifiable(_allPairs);
  Set<String> get savedIds => Set<String>.unmodifiable(_savedIds);
  Set<String> get masteredIds => Set<String>.unmodifiable(_masteredIds);
  List<QuizResult> get quizHistory =>
      List<QuizResult>.unmodifiable(_quizHistory);
  List<StudyHistoryEntry> get studyHistory =>
      List<StudyHistoryEntry>.unmodifiable(_studyHistory);

  int get dailyGoal => _dailyGoal;
  int get reviewedToday => _reviewedToday;
  int get streakDays => _streakDays;

  String get searchQuery => _searchQuery;
  WordCategory? get exploreCategory => _exploreCategory;
  DifficultyLevel? get exploreDifficulty => _exploreDifficulty;
  PartOfSpeech? get explorePos => _explorePos;
  PairSortOrder get sortOrder => _sortOrder;
  List<String> get recentSearches => List<String>.unmodifiable(_recentSearches);

  FlashcardDeckFilter get flashcardDeckFilter => _flashcardDeckFilter;
  WordCategory? get flashcardCategory => _flashcardCategory;
  DifficultyLevel? get flashcardDifficulty => _flashcardDifficulty;
  int get flashcardSessionToken => _flashcardSessionToken;

  DifficultyLevel? get quizPresetDifficulty => _quizPresetDifficulty;
  QuizMode? get quizPresetMode => _quizPresetMode;
  bool get quizPresetTimed => _quizPresetTimed;
  bool get quizPresetSavedOnly => _quizPresetSavedOnly;
  int get quizSessionToken => _quizSessionToken;

  bool get hasActiveExploreFilters =>
      _searchQuery.trim().isNotEmpty ||
      _exploreCategory != null ||
      _exploreDifficulty != null ||
      _explorePos != null;

  List<OppositePair> get filteredPairs {
    if (_searchQuery.trim().isNotEmpty) {
      return smartSearchMatches.map((m) => m.pair).toList();
    }
    return _filterUseCase(
      pairs: _allPairs,
      category: _exploreCategory,
      difficulty: _exploreDifficulty,
      partOfSpeech: _explorePos,
      sortOrder: _sortOrder,
    );
  }

  /// Relevance-ranked smart search results for the active Explore query.
  List<SearchMatch> get smartSearchMatches => _smartSearchUseCase(
        pairs: _allPairs,
        rawQuery: _searchQuery,
        category: _exploreCategory,
        difficulty: _exploreDifficulty,
        partOfSpeech: _explorePos,
      );

  /// Runs instant smart search for any arbitrary query (used by Home dropdown).
  List<SearchMatch> instantSearch(String query, {int limit = 5}) {
    final matches = _smartSearchUseCase(
      pairs: _allPairs,
      rawQuery: query,
    );
    return matches.take(limit).toList();
  }

  List<OppositePair> get savedPairs => _filterUseCase(
        pairs: _allPairs,
        onlyIds: _savedIds,
        sortOrder: PairSortOrder.alphabetical,
      );

  List<OppositePair> get masteredPairs => _filterUseCase(
        pairs: _allPairs,
        onlyIds: _masteredIds,
        sortOrder: PairSortOrder.alphabetical,
      );

  /// Deterministic daily highlight pair based on calendar day (or Admin pin).
  OppositePair get wordOfTheDay {
    if (_allPairs.isEmpty) {
      throw StateError('Dataset must not be empty');
    }
    if (_pinnedDailyPairId != null) {
      final pinned = findById(_pinnedDailyPairId!);
      if (pinned != null) return pinned;
    }
    final now = DateTime.now();
    final daySeed = now.year * 10000 + now.month * 100 + now.day;
    return _allPairs[daySeed % _allPairs.length];
  }

  StudyStats get stats {
    final quizzesTaken = _quizHistory.length;
    final avgAccuracy = quizzesTaken == 0
        ? 0.0
        : _quizHistory.fold<double>(0, (sum, r) => sum + r.accuracy) /
            quizzesTaken;

    return StudyStats(
      totalPairs: _allPairs.length,
      savedCount: _savedIds.length,
      masteredCount: _masteredIds.length,
      reviewedToday: _reviewedToday,
      dailyGoal: _dailyGoal,
      streakDays: _streakDays,
      quizzesTaken: quizzesTaken,
      averageAccuracy: avgAccuracy,
    );
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    final saved = await _repository.loadSavedIds();
    final mastered = await _repository.loadMasteredIds();
    final history = await _repository.loadQuizHistory();
    final goal = await _repository.loadDailyGoal();
    final streak = await _repository.loadStreakState();
    final themePref = await _repository.loadThemePreference();
    final onboardingDone = await _repository.loadOnboardingCompleted();
    final currentUser = await _repository.loadCurrentUser();
    final accounts = await _repository.loadRegisteredAccounts();
    final recents = await _repository.loadRecentSearches();
    final studyHistory = await _repository.loadStudyHistory();
    final paletteId = await _repository.loadColorPalettePreference();
    final reminders = await _repository.loadReminderSettings();
    final customPairs = await _repository.loadCustomPairs();
    final deletedIds = await _repository.loadDeletedPairIds();
    final customQuestions = await _repository.loadCustomQuestions();
    final pinnedDailyId = await _repository.loadPinnedDailyPairId();
    final customQuotes = await _repository.loadCustomQuotes();
    final schemaVersion = await _repository.getDbSchemaVersion();

    final todayKey = formatDateKey(DateTime.now());
    final yesterdayKey =
        formatDateKey(DateTime.now().subtract(const Duration(days: 1)));

    _savedIds = saved;
    _masteredIds = mastered;
    _quizHistory = history;
    _dailyGoal = goal;

    if (streak.lastDate == todayKey) {
      _reviewedToday = streak.reviewedToday;
      _lastStudyDate = streak.lastDate;
      _streakDays = streak.streakDays;
    } else if (streak.lastDate == yesterdayKey) {
      _reviewedToday = 0;
      _lastStudyDate = streak.lastDate;
      _streakDays = streak.streakDays;
    } else {
      _reviewedToday = 0;
      _lastStudyDate = streak.lastDate;
      _streakDays = 0;
    }

    _themeMode = _parseThemeMode(themePref);
    _colorPalette = AppColorPalette.fromId(paletteId);
    _reminderSettings = reminders;
    _onboardingCompleted = onboardingDone;
    _currentUser = currentUser;
    _registeredAccounts = accounts;
    _recentSearches = recents;
    _studyHistory = studyHistory;
    _customPairs = customPairs;
    _deletedPairIds = deletedIds;
    _customQuestions = customQuestions;
    _pinnedDailyPairId = pinnedDailyId;
    _customQuotes = customQuotes;
    _dbSchemaVersion = schemaVersion;
    _rebuildMergedPairs();
    _isInitialized = true;
    notifyListeners();
  }

  void _rebuildMergedPairs() {
    final map = <String, OppositePair>{};
    for (final base in _basePairs) {
      if (!_deletedPairIds.contains(base.id)) {
        map[base.id] = base;
      }
    }
    for (final custom in _customPairs) {
      if (!_deletedPairIds.contains(custom.id)) {
        map[custom.id] = custom;
      }
    }
    final merged = map.values.toList();
    // Always guarantee at least the first base pair exists to prevent empty-state crashes.
    _allPairs = merged.isNotEmpty ? merged : List<OppositePair>.of(_basePairs.take(1));
  }

  // ── Profile, Color Themes & Reminders ────────────────────────────────────

  Future<void> updateUserName(String newName) async {
    final trimmed = newName.trim();
    if (trimmed.length < 2) return;
    final current = _currentUser;
    if (current == null) return;
    final updated = UserProfile(
      name: trimmed,
      email: current.email,
      isGuest: false,
      createdAt: current.createdAt,
    );
    _currentUser = updated;
    notifyListeners();
    await _repository.saveCurrentUser(updated);
  }

  void setColorPalette(AppColorPalette palette) {
    if (_colorPalette == palette) return;
    _colorPalette = palette;
    notifyListeners();
    unawaited(_repository.saveColorPalettePreference(palette.id));
  }

  void updateReminderSettings(ReminderSettings settings) {
    _reminderSettings = settings;
    notifyListeners();
    unawaited(_repository.saveReminderSettings(settings));
  }

  // ── Admin Dashboard CMS (offline local database) ─────────────────────────

  Future<void> upsertWordPair(OppositePair pair) async {
    final existingIdx = _customPairs.indexWhere((p) => p.id == pair.id);
    final updated = List<OppositePair>.of(_customPairs);
    if (existingIdx >= 0) {
      updated[existingIdx] = pair;
    } else {
      updated.insert(0, pair);
    }
    _deletedPairIds.remove(pair.id);
    _customPairs = updated;
    _rebuildMergedPairs();
    notifyListeners();
    await Future.wait(<Future<void>>[
      _repository.saveCustomPairs(_customPairs),
      _repository.saveDeletedPairIds(_deletedPairIds),
    ]);
  }

  Future<void> deleteWordPair(String pairId) async {
    if (_allPairs.length <= 1) return;
    _customPairs = _customPairs.where((p) => p.id != pairId).toList();
    if (_basePairs.any((p) => p.id == pairId)) {
      _deletedPairIds.add(pairId);
    }
    if (_pinnedDailyPairId == pairId) {
      _pinnedDailyPairId = null;
      await _repository.savePinnedDailyPairId(null);
    }
    _rebuildMergedPairs();
    notifyListeners();
    await Future.wait(<Future<void>>[
      _repository.saveCustomPairs(_customPairs),
      _repository.saveDeletedPairIds(_deletedPairIds),
    ]);
  }

  Future<void> restoreDefaultPairs() async {
    _customPairs = <OppositePair>[];
    _deletedPairIds = <String>{};
    _pinnedDailyPairId = null;
    _rebuildMergedPairs();
    notifyListeners();
    await Future.wait(<Future<void>>[
      _repository.saveCustomPairs(_customPairs),
      _repository.saveDeletedPairIds(_deletedPairIds),
      _repository.savePinnedDailyPairId(null),
    ]);
  }

  Future<void> upsertCustomQuestion(CustomQuestion question) async {
    final updated = List<CustomQuestion>.of(_customQuestions);
    final idx = updated.indexWhere((q) => q.id == question.id);
    if (idx >= 0) {
      updated[idx] = question;
    } else {
      updated.insert(0, question);
    }
    _customQuestions = updated;
    notifyListeners();
    await _repository.saveCustomQuestions(_customQuestions);
  }

  Future<void> deleteCustomQuestion(String questionId) async {
    _customQuestions =
        _customQuestions.where((q) => q.id != questionId).toList();
    notifyListeners();
    await _repository.saveCustomQuestions(_customQuestions);
  }

  Future<void> pinDailyPair(String? pairId) async {
    _pinnedDailyPairId = pairId;
    notifyListeners();
    await _repository.savePinnedDailyPairId(pairId);
  }

  Future<void> addMotivationQuote(String quote) async {
    final trimmed = quote.trim();
    if (trimmed.length < 5) return;
    _customQuotes = <String>[trimmed, ..._customQuotes];
    notifyListeners();
    await _repository.saveCustomQuotes(_customQuotes);
  }

  Future<void> removeMotivationQuote(String quote) async {
    _customQuotes = _customQuotes.where((q) => q != quote).toList();
    notifyListeners();
    await _repository.saveCustomQuotes(_customQuotes);
  }

  Future<String> exportDatabaseJson() => _repository.exportDatabaseJson();

  // ── Text-to-Speech Pronunciation ─────────────────────────────────────────

  void setSpeechAccent(SpeechAccent accent) {
    if (_speechAccent == accent) return;
    _speechAccent = accent;
    notifyListeners();
  }

  /// Speaks [text] aloud using the selected accent and optional slow rate.
  /// Returns `true` if device TTS accepted the utterance, `false` otherwise.
  Future<bool> speakText(String text, {bool slow = false}) async {
    _currentlySpeakingText = text;
    notifyListeners();
    final ok = await _speechService.speak(
      text,
      accent: _speechAccent,
      slow: slow,
    );
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (_currentlySpeakingText == text) {
        _currentlySpeakingText = null;
        notifyListeners();
      }
    });
    return ok;
  }

  Future<bool> speakPair(OppositePair pair, {bool slow = false}) {
    return speakText(
      '${pair.word}. Opposite: ${pair.opposite}',
      slow: slow,
    );
  }

  Future<void> stopSpeaking() async {
    _currentlySpeakingText = null;
    notifyListeners();
    await _speechService.stop();
  }

  @override
  void dispose() {
    _speechService.dispose();
    super.dispose();
  }

  // ── Authentication (offline-first local demo accounts) ───────────────────

  /// Registers a new local learner account. Returns an error message on
  /// conflict, or `null` when registration succeeds.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final alreadyExists = _registeredAccounts.any(
      (account) => account['email'] == normalizedEmail,
    );
    if (alreadyExists) {
      return 'An account with this email already exists. Please sign in.';
    }

    final hash = FormValidators.hashForLocalDemo(
      email: normalizedEmail,
      password: password,
    );
    final now = DateTime.now();
    final updatedAccounts = <Map<String, String>>[
      ..._registeredAccounts,
      <String, String>{
        'name': name.trim(),
        'email': normalizedEmail,
        'passwordHash': hash,
        'createdAt': now.toIso8601String(),
      },
    ];

    final profile = UserProfile(
      name: name.trim(),
      email: normalizedEmail,
      isGuest: false,
      createdAt: now,
    );

    _registeredAccounts = updatedAccounts;
    _currentUser = profile;
    _onboardingCompleted = true;
    notifyListeners();

    await Future.wait(<Future<void>>[
      _repository.saveRegisteredAccounts(updatedAccounts),
      _repository.saveCurrentUser(profile),
      _repository.saveOnboardingCompleted(true),
    ]);
    return null;
  }

  /// Authenticates against locally registered demo accounts. Returns an error
  /// message when credentials do not match, or `null` on success.
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    Map<String, String>? matched;
    for (final account in _registeredAccounts) {
      if (account['email'] == normalizedEmail) {
        matched = account;
        break;
      }
    }

    if (matched == null) {
      return 'No account found for this email. Try creating an account first.';
    }

    final expectedHash = matched['passwordHash'] ?? '';
    final providedHash = FormValidators.hashForLocalDemo(
      email: normalizedEmail,
      password: password,
    );
    if (providedHash != expectedHash) {
      return 'Incorrect password. Please try again.';
    }

    final profile = UserProfile(
      name: matched['name'] ?? 'Learner',
      email: normalizedEmail,
      isGuest: false,
      createdAt: DateTime.tryParse(matched['createdAt'] ?? '') ?? DateTime.now(),
    );

    _currentUser = profile;
    _onboardingCompleted = true;
    notifyListeners();

    await Future.wait(<Future<void>>[
      _repository.saveCurrentUser(profile),
      _repository.saveOnboardingCompleted(true),
    ]);
    return null;
  }

  Future<void> continueAsGuest() async {
    final guest = UserProfile.guest();
    _currentUser = guest;
    _onboardingCompleted = true;
    notifyListeners();

    await Future.wait(<Future<void>>[
      _repository.saveCurrentUser(guest),
      _repository.saveOnboardingCompleted(true),
    ]);
  }

  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
    await _repository.saveCurrentUser(null);
  }

  void completeOnboarding() {
    if (_onboardingCompleted) return;
    _onboardingCompleted = true;
    notifyListeners();
    unawaited(_repository.saveOnboardingCompleted(true));
  }

  void replayOnboarding() {
    _onboardingCompleted = false;
    notifyListeners();
    unawaited(_repository.saveOnboardingCompleted(false));
  }

  // ── Navigation helpers ───────────────────────────────────────────────────

  void setTab(int index) {
    if (index == _selectedTabIndex) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void openExploreWithCategory(WordCategory category) {
    _exploreCategory = category;
    _exploreDifficulty = null;
    _explorePos = null;
    _searchQuery = '';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void openExploreWithDifficulty(DifficultyLevel difficulty) {
    _exploreCategory = null;
    _exploreDifficulty = difficulty;
    _explorePos = null;
    _searchQuery = '';
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void openExploreWithQuery(String query) {
    final trimmed = query.trim();
    _exploreCategory = null;
    _exploreDifficulty = null;
    _explorePos = null;
    _searchQuery = trimmed;
    if (trimmed.isNotEmpty) {
      addRecentSearch(trimmed);
    }
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    _recentSearches = <String>[
      trimmed,
      ..._recentSearches.where(
        (item) => item.toLowerCase() != trimmed.toLowerCase(),
      ),
    ].take(AppConstants.maxRecentSearches).toList();
    notifyListeners();
    unawaited(_repository.saveRecentSearches(_recentSearches));
  }

  void removeRecentSearch(String query) {
    _recentSearches = _recentSearches
        .where((item) => item.toLowerCase() != query.toLowerCase())
        .toList();
    notifyListeners();
    unawaited(_repository.saveRecentSearches(_recentSearches));
  }

  void clearRecentSearches() {
    if (_recentSearches.isEmpty) return;
    _recentSearches = <String>[];
    notifyListeners();
    unawaited(_repository.saveRecentSearches(_recentSearches));
  }

  void openFlashcards({
    FlashcardDeckFilter filter = FlashcardDeckFilter.all,
    WordCategory? category,
    DifficultyLevel? difficulty,
  }) {
    _flashcardDeckFilter = filter;
    _flashcardCategory = category;
    _flashcardDifficulty = difficulty;
    _flashcardSessionToken++;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  void openQuizWithDifficulty(DifficultyLevel? difficulty) {
    _quizPresetDifficulty = difficulty;
    _quizPresetMode = null;
    _quizPresetTimed = false;
    _quizPresetSavedOnly = false;
    _quizSessionToken++;
    _selectedTabIndex = 3;
    notifyListeners();
  }

  void openQuizPreset({
    QuizMode? mode,
    DifficultyLevel? difficulty,
    bool timed = false,
    bool savedOnly = false,
  }) {
    _quizPresetMode = mode;
    _quizPresetDifficulty = difficulty;
    _quizPresetTimed = timed;
    _quizPresetSavedOnly = savedOnly;
    _quizSessionToken++;
    _selectedTabIndex = 3;
    notifyListeners();
  }

  void openQuizTab() {
    _selectedTabIndex = 3;
    notifyListeners();
  }

  void openSavedTab() {
    _selectedTabIndex = 4;
    notifyListeners();
  }

  // ── Explore filter actions ───────────────────────────────────────────────

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setExploreCategory(WordCategory? category) {
    if (_exploreCategory == category) return;
    _exploreCategory = category;
    notifyListeners();
  }

  void setExploreDifficulty(DifficultyLevel? difficulty) {
    if (_exploreDifficulty == difficulty) return;
    _exploreDifficulty = difficulty;
    notifyListeners();
  }

  void setExplorePos(PartOfSpeech? pos) {
    if (_explorePos == pos) return;
    _explorePos = pos;
    notifyListeners();
  }

  void setSortOrder(PairSortOrder order) {
    if (_sortOrder == order) return;
    _sortOrder = order;
    notifyListeners();
  }

  void clearExploreFilters() {
    _searchQuery = '';
    _exploreCategory = null;
    _exploreDifficulty = null;
    _explorePos = null;
    notifyListeners();
  }

  // ── Bookmark & mastery actions ───────────────────────────────────────────

  bool isSaved(String pairId) => _savedIds.contains(pairId);

  bool isMastered(String pairId) => _masteredIds.contains(pairId);

  void toggleSaved(String pairId) {
    if (_savedIds.contains(pairId)) {
      _savedIds.remove(pairId);
    } else {
      _savedIds.add(pairId);
    }
    notifyListeners();
    unawaited(_repository.saveSavedIds(_savedIds));
  }

  void saveMultiple(Iterable<String> pairIds) {
    var changed = false;
    for (final id in pairIds) {
      if (_savedIds.add(id)) {
        changed = true;
      }
    }
    if (!changed) return;
    notifyListeners();
    unawaited(_repository.saveSavedIds(_savedIds));
  }

  void clearAllSaved() {
    if (_savedIds.isEmpty) return;
    _savedIds.clear();
    notifyListeners();
    unawaited(_repository.saveSavedIds(_savedIds));
  }

  void setMastered(String pairId, bool mastered) {
    final changed =
        mastered ? _masteredIds.add(pairId) : _masteredIds.remove(pairId);
    if (!changed) return;
    notifyListeners();
    unawaited(_repository.saveMasteredIds(_masteredIds));
  }

  void toggleMastered(String pairId) {
    final willBeMastered = !_masteredIds.contains(pairId);
    setMastered(pairId, willBeMastered);
    if (willBeMastered) {
      recordStudyActivity(count: 1);
    }
  }

  int countByCategory(WordCategory category) =>
      _allPairs.where((pair) => pair.category == category).length;

  int masteredCountByCategory(WordCategory category) => _allPairs
      .where((pair) => pair.category == category && _masteredIds.contains(pair.id))
      .length;

  int countByDifficulty(DifficultyLevel level) =>
      _allPairs.where((pair) => pair.difficulty == level).length;

  int masteredCountByDifficulty(DifficultyLevel level) => _allPairs
      .where((pair) => pair.difficulty == level && _masteredIds.contains(pair.id))
      .length;

  OppositePair? findById(String id) {
    for (final pair in _allPairs) {
      if (pair.id == id) return pair;
    }
    return null;
  }

  // ── Flashcard deck builder ───────────────────────────────────────────────

  List<OppositePair> buildFlashcardDeck({
    required FlashcardDeckFilter filter,
    WordCategory? category,
    DifficultyLevel? difficulty,
    bool shuffle = false,
  }) {
    final Set<String>? onlyIds = switch (filter) {
      FlashcardDeckFilter.all => null,
      FlashcardDeckFilter.saved => _savedIds,
      FlashcardDeckFilter.mastered => _masteredIds,
      FlashcardDeckFilter.unmastered => null,
    };

    final Set<String>? excludeIds =
        filter == FlashcardDeckFilter.unmastered ? _masteredIds : null;

    final deck = _filterUseCase(
      pairs: _allPairs,
      category: category,
      difficulty: difficulty,
      onlyIds: onlyIds,
      excludeIds: excludeIds,
      sortOrder: PairSortOrder.alphabetical,
    );

    if (shuffle) {
      deck.shuffle();
    }
    return deck;
  }

  // ── Quiz generator & history ─────────────────────────────────────────────

  List<QuizQuestion> createQuiz({
    required QuizMode mode,
    required int questionCount,
    WordCategory? category,
    DifficultyLevel? difficulty,
    bool savedOnly = false,
    Set<String>? onlyIds,
  }) {
    final pool = _filterUseCase(
      pairs: _allPairs,
      category: category,
      difficulty: difficulty,
      onlyIds: onlyIds ?? (savedOnly ? _savedIds : null),
      sortOrder: PairSortOrder.alphabetical,
    );

    final generated = _generateQuizUseCase(
      allPairs: _allPairs,
      pool: pool,
      mode: mode,
      count: questionCount,
    );

    // Include matching Admin-created custom MCQ questions when not retrying specific IDs.
    if (onlyIds == null &&
        !savedOnly &&
        (mode == QuizMode.wordToOpposite || mode == QuizMode.mixed) &&
        _customQuestions.isNotEmpty) {
      final matching = _customQuestions.where((q) {
        if (category != null && q.category != category) return false;
        if (difficulty != null && q.difficulty != difficulty) return false;
        return true;
      }).toList();
      if (matching.isNotEmpty && generated.isNotEmpty) {
        final fallbackPair = pool.isNotEmpty ? pool.first : _allPairs.first;
        final customQuizQuestions = matching
            .take((questionCount / 3).ceil())
            .map(
              (cq) => QuizQuestion(
                id: 'custom_${cq.id}',
                pair: fallbackPair,
                kind: QuestionKind.multipleChoice,
                promptLabel: 'Custom Question',
                promptText: cq.prompt,
                options: cq.options,
                correctIndex: cq.correctIndex,
                explanation: cq.explanation,
              ),
            )
            .toList();
        final merged = <QuizQuestion>[
          ...customQuizQuestions,
          ...generated,
        ].take(questionCount).toList();
        return merged;
      }
    }

    return generated;
  }

  void recordQuizResult(QuizResult result) {
    _quizHistory = <QuizResult>[result, ..._quizHistory]
        .take(AppConstants.maxQuizHistoryItems)
        .toList();

    // Record each answered pair into learning history without spamming saves.
    if (result.answers.isNotEmpty) {
      recordWordsStudied(
        result.answers.map((a) => a.pairId),
        source: StudySource.quiz,
      );
    }

    // Keep mastery intentional, but record study progress equal to questions answered.
    recordStudyActivity(count: result.correctCount.clamp(1, 10));
    notifyListeners();
    unawaited(_repository.saveQuizHistory(_quizHistory));
  }

  // ── Learning history (studied words) ─────────────────────────────────────

  void recordWordStudied(
    String pairId, {
    required StudySource source,
  }) {
    recordWordsStudied(<String>[pairId], source: source);
  }

  void recordWordsStudied(
    Iterable<String> pairIds, {
    required StudySource source,
  }) {
    final now = DateTime.now();
    final updated = List<StudyHistoryEntry>.of(_studyHistory);
    var changed = false;

    for (final id in pairIds) {
      if (findById(id) == null) continue;
      final existingIdx = updated.indexWhere((e) => e.pairId == id);
      if (existingIdx >= 0) {
        final existing = updated.removeAt(existingIdx);
        updated.insert(
          0,
          existing.copyWith(
            lastStudiedAt: now,
            lastSource: source,
            timesStudied: existing.timesStudied + 1,
          ),
        );
      } else {
        updated.insert(
          0,
          StudyHistoryEntry(
            pairId: id,
            lastStudiedAt: now,
            lastSource: source,
            timesStudied: 1,
          ),
        );
      }
      changed = true;
    }

    if (!changed) return;
    _studyHistory = updated.take(AppConstants.maxStudyHistoryItems).toList();
    notifyListeners();
    unawaited(_repository.saveStudyHistory(_studyHistory));
  }

  void clearLearningHistory() {
    if (_studyHistory.isEmpty && _quizHistory.isEmpty) return;
    _studyHistory = <StudyHistoryEntry>[];
    _quizHistory = <QuizResult>[];
    notifyListeners();
    unawaited(
      Future.wait(<Future<void>>[
        _repository.saveStudyHistory(_studyHistory),
        _repository.saveQuizHistory(_quizHistory),
      ]),
    );
  }

  // ── Daily streak & settings ──────────────────────────────────────────────

  void recordStudyActivity({int count = 1}) {
    if (count <= 0) return;

    final todayKey = formatDateKey(DateTime.now());
    final yesterdayKey =
        formatDateKey(DateTime.now().subtract(const Duration(days: 1)));

    if (_lastStudyDate == todayKey) {
      _reviewedToday += count;
    } else {
      _streakDays = _lastStudyDate == yesterdayKey ? _streakDays + 1 : 1;
      _lastStudyDate = todayKey;
      _reviewedToday = count;
    }

    notifyListeners();
    unawaited(
      _repository.saveStreakState(
        reviewedToday: _reviewedToday,
        lastDate: _lastStudyDate,
        streakDays: _streakDays,
      ),
    );
  }

  void setDailyGoal(int goal) {
    final clamped = goal.clamp(3, 30);
    if (_dailyGoal == clamped) return;
    _dailyGoal = clamped;
    notifyListeners();
    unawaited(_repository.saveDailyGoal(_dailyGoal));
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    unawaited(_repository.saveThemePreference(_serializeThemeMode(mode)));
  }

  void cycleThemeMode() {
    final next = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    setThemeMode(next);
  }

  Future<void> resetAllProgress() async {
    _savedIds = <String>{};
    _masteredIds = <String>{};
    _quizHistory = <QuizResult>[];
    _studyHistory = <StudyHistoryEntry>[];
    _reviewedToday = 0;
    _lastStudyDate = '';
    _streakDays = 0;
    notifyListeners();
    await _repository.clearAllProgress();
  }

  ThemeMode _parseThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  String _serializeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }
}

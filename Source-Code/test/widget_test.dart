import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oppor/app.dart';
import 'package:oppor/core/services/speech_service.dart';
import 'package:oppor/core/theme/app_theme.dart';
import 'package:oppor/data/datasources/opposite_words_local_data.dart';
import 'package:oppor/domain/entities/custom_question.dart';
import 'package:oppor/domain/entities/opposite_pair.dart';
import 'package:oppor/domain/entities/quiz_result.dart';
import 'package:oppor/domain/entities/reminder_settings.dart';
import 'package:oppor/domain/entities/study_history_entry.dart';
import 'package:oppor/domain/entities/user_profile.dart';
import 'package:oppor/domain/entities/word_enums.dart';
import 'package:oppor/domain/repositories/opposite_repository.dart';
import 'package:oppor/presentation/controllers/oppor_controller.dart';
import 'package:oppor/presentation/screens/saved_screen.dart';

class _FakeSpeechService implements SpeechService {
  final List<String> spoken = <String>[];
  SpeechAccent? lastAccent;
  bool lastSlow = false;

  @override
  Future<bool> speak(
    String text, {
    SpeechAccent accent = SpeechAccent.us,
    bool slow = false,
  }) async {
    spoken.add(text);
    lastAccent = accent;
    lastSlow = slow;
    return true;
  }

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

class _InMemoryOppositeRepository implements OppositeRepository {
  Set<String> _saved = <String>{};
  Set<String> _mastered = <String>{};
  List<QuizResult> _history = <QuizResult>[];
  int _dailyGoal = 8;
  int _reviewedToday = 0;
  String _lastDate = '';
  int _streakDays = 0;
  String _theme = 'system';
  String _palette = 'indigo';
  bool _onboardingCompleted = false;
  UserProfile? _currentUser;
  List<Map<String, String>> _registeredAccounts = <Map<String, String>>[];
  List<String> _recentSearches = <String>[];
  List<StudyHistoryEntry> _studyHistory = <StudyHistoryEntry>[];
  ReminderSettings _reminderSettings = const ReminderSettings();
  List<OppositePair> _customPairs = <OppositePair>[];
  Set<String> _deletedPairIds = <String>{};
  List<CustomQuestion> _customQuestions = <CustomQuestion>[];
  String? _pinnedDailyPairId;
  List<String> _customQuotes = <String>[];

  @override
  List<OppositePair> getAllPairs() => kOppositePairsDataset;

  @override
  Future<Set<String>> loadSavedIds() async => Set<String>.of(_saved);

  @override
  Future<void> saveSavedIds(Set<String> ids) async {
    _saved = Set<String>.of(ids);
  }

  @override
  Future<Set<String>> loadMasteredIds() async => Set<String>.of(_mastered);

  @override
  Future<void> saveMasteredIds(Set<String> ids) async {
    _mastered = Set<String>.of(ids);
  }

  @override
  Future<List<QuizResult>> loadQuizHistory() async =>
      List<QuizResult>.of(_history);

  @override
  Future<void> saveQuizHistory(List<QuizResult> history) async {
    _history = List<QuizResult>.of(history);
  }

  @override
  Future<int> loadDailyGoal() async => _dailyGoal;

  @override
  Future<void> saveDailyGoal(int goal) async {
    _dailyGoal = goal;
  }

  @override
  Future<({int reviewedToday, String lastDate, int streakDays})>
      loadStreakState() async {
    return (
      reviewedToday: _reviewedToday,
      lastDate: _lastDate,
      streakDays: _streakDays,
    );
  }

  @override
  Future<void> saveStreakState({
    required int reviewedToday,
    required String lastDate,
    required int streakDays,
  }) async {
    _reviewedToday = reviewedToday;
    _lastDate = lastDate;
    _streakDays = streakDays;
  }

  @override
  Future<String> loadThemePreference() async => _theme;

  @override
  Future<void> saveThemePreference(String mode) async {
    _theme = mode;
  }

  @override
  Future<String> loadColorPalettePreference() async => _palette;

  @override
  Future<void> saveColorPalettePreference(String paletteId) async {
    _palette = paletteId;
  }

  @override
  Future<bool> loadOnboardingCompleted() async => _onboardingCompleted;

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    _onboardingCompleted = completed;
  }

  @override
  Future<UserProfile?> loadCurrentUser() async => _currentUser;

  @override
  Future<void> saveCurrentUser(UserProfile? user) async {
    _currentUser = user;
  }

  @override
  Future<List<Map<String, String>>> loadRegisteredAccounts() async =>
      List<Map<String, String>>.of(_registeredAccounts);

  @override
  Future<void> saveRegisteredAccounts(
    List<Map<String, String>> accounts,
  ) async {
    _registeredAccounts = List<Map<String, String>>.of(accounts);
  }

  @override
  Future<List<String>> loadRecentSearches() async =>
      List<String>.of(_recentSearches);

  @override
  Future<void> saveRecentSearches(List<String> queries) async {
    _recentSearches = List<String>.of(queries);
  }

  @override
  Future<List<StudyHistoryEntry>> loadStudyHistory() async =>
      List<StudyHistoryEntry>.of(_studyHistory);

  @override
  Future<void> saveStudyHistory(List<StudyHistoryEntry> entries) async {
    _studyHistory = List<StudyHistoryEntry>.of(entries);
  }

  @override
  Future<ReminderSettings> loadReminderSettings() async => _reminderSettings;

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    _reminderSettings = settings;
  }

  @override
  Future<List<OppositePair>> loadCustomPairs() async =>
      List<OppositePair>.of(_customPairs);

  @override
  Future<void> saveCustomPairs(List<OppositePair> pairs) async {
    _customPairs = List<OppositePair>.of(pairs);
  }

  @override
  Future<Set<String>> loadDeletedPairIds() async =>
      Set<String>.of(_deletedPairIds);

  @override
  Future<void> saveDeletedPairIds(Set<String> ids) async {
    _deletedPairIds = Set<String>.of(ids);
  }

  @override
  Future<List<CustomQuestion>> loadCustomQuestions() async =>
      List<CustomQuestion>.of(_customQuestions);

  @override
  Future<void> saveCustomQuestions(List<CustomQuestion> questions) async {
    _customQuestions = List<CustomQuestion>.of(questions);
  }

  @override
  Future<String?> loadPinnedDailyPairId() async => _pinnedDailyPairId;

  @override
  Future<void> savePinnedDailyPairId(String? pairId) async {
    _pinnedDailyPairId = pairId;
  }

  @override
  Future<List<String>> loadCustomQuotes() async =>
      List<String>.of(_customQuotes);

  @override
  Future<void> saveCustomQuotes(List<String> quotes) async {
    _customQuotes = List<String>.of(quotes);
  }

  @override
  Future<String> exportDatabaseJson() async => '{}';

  @override
  Future<int> getDbSchemaVersion() async => 2;

  @override
  Future<void> clearAllProgress() async {
    _saved.clear();
    _mastered.clear();
    _history.clear();
    _reviewedToday = 0;
    _lastDate = '';
    _streakDays = 0;
  }
}

void main() {
  testWidgets('Splash screen displays Oppora branding and transitions to onboarding',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(OpporApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('OPPOR'), findsOneWidget);
    expect(find.text('OPPORA  •  ENGLISH OPPOSITES'), findsOneWidget);
    expect(find.text('Tap anywhere to continue'), findsOneWidget);

    await tester.tap(find.text('OPPOR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));

    expect(find.text('01  •  LEARN'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Onboarding walks through Learn, Practise, and Master screens',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(OpporApp(controller: controller, showSplash: false));
    await tester.pump(const Duration(milliseconds: 300));

    // Page 1: Learn
    expect(find.text('01  •  LEARN'), findsOneWidget);
    expect(find.text('Learn with Clear\nExamples & Context'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 500));

    // Page 2: Practise
    expect(find.text('02  •  PRACTISE'), findsOneWidget);
    expect(find.text('Practise Actively\nThrough Play'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 500));

    // Page 3: Master
    expect(find.text('03  •  MASTER'), findsOneWidget);
    expect(find.text('Master Opposites\n& Track Progress'), findsOneWidget);

    await tester.tap(find.text('Start Learning'));
    await tester.pumpAndSettle();

    expect(controller.onboardingCompleted, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  testWidgets('Auth screen validates forms and allows guest sign-in',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
      ),
    );
    await tester.pumpAndSettle();

    // Empty submit triggers validation errors
    await tester.tap(find.text('Sign In').last);
    await tester.pump();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Switch to Sign Up form
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    // Continue as Guest enters main app
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    expect(controller.isAuthenticated, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('OPPOR app shell renders navigation and switches tabs',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('OPPOR'), findsOneWidget);
    expect(find.text('Daily Opposite Word'), findsOneWidget);
    expect(find.text('MEANINGS'), findsOneWidget);
    expect(find.text('EXAMPLE SENTENCES'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Emotions'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
    expect(find.text('Nature'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Daily Life'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Flashcards'), findsWidgets);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Search'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Practice Quiz'), findsOneWidget);
    expect(find.text('Start Quiz'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Your Library'), findsOneWidget);
  });

  testWidgets('Bookmarking updates saved count and appears in Saved tab',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    controller.toggleSaved('ev_01');
    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('Cold'), findsOneWidget);
  });

  testWidgets('Smart Search shows instant opposite banner for natural queries',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(1);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    controller.setSearchQuery('opposite of calm');
    await tester.pumpAndSettle();

    expect(
      find.textContaining('INSTANT OPPOSITE'),
      findsOneWidget,
    );
    expect(find.text('Calm'), findsWidgets);
    expect(find.text('Anxious'), findsWidgets);
  });

  testWidgets('Flashcards flip smoothly, show hint, and grade with undo',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(2);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Card 1 of 72'), findsOneWidget);
    expect(find.text('Reveal Opposite'), findsOneWidget);

    // Flip the card
    await tester.tap(find.text('Reveal Opposite'));
    await tester.pumpAndSettle();

    expect(find.text('Got It!'), findsOneWidget);
    expect(find.text('Still Learning'), findsOneWidget);

    // Grade as Got It! and advance
    await tester.tap(find.text('Got It!'));
    await tester.pumpAndSettle();
    expect(find.text('Card 2 of 72'), findsOneWidget);
    expect(controller.stats.masteredCount, 1);

    // Undo restores Card 1
    await tester.tap(find.byTooltip('Undo last card'));
    await tester.pumpAndSettle();
    expect(find.text('Card 1 of 72'), findsOneWidget);
    expect(controller.stats.masteredCount, 0);
  });

  testWidgets('Selecting a word shows opposite, meaning, and pronunciation',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.toggleSaved('ev_01');
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Saved card shows pronunciation and BOTH real-life example sentences inline
    expect(find.textContaining('/hɒt/'), findsOneWidget);
    expect(find.textContaining('/koʊld/'), findsOneWidget);
    expect(find.text('REAL-LIFE EXAMPLES'), findsOneWidget);
    expect(
      find.textContaining('the soup is very hot right now'),
      findsOneWidget,
    );
    expect(
      find.textContaining('a tall glass of cold lemonade'),
      findsOneWidget,
    );

    // Open Word Detail screen
    await tester.tap(find.text('Hot'));
    await tester.pumpAndSettle();

    expect(find.text('PRONUNCIATION & AUDIO (TTS)'), findsOneWidget);
    expect(find.text('Hear Pair'), findsOneWidget);
    expect(find.text('SELECTED WORD'), findsOneWidget);
    expect(find.text('OPPOSITE WORD'), findsOneWidget);
    expect(find.text('MEANING'), findsNWidgets(2));
    expect(
      find.text('Having a high temperature or giving off strong heat.'),
      findsOneWidget,
    );
    expect(
      find.text('Having a low temperature with little or no warmth.'),
      findsOneWidget,
    );
  });

  testWidgets('Learning levels render and launch level-filtered flashcards',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning Levels'), findsOneWidget);
    expect(find.text('Beginner'), findsWidgets);
    expect(find.text('Intermediate'), findsWidgets);
    expect(find.text('Advanced'), findsWidgets);
    expect(find.text('A1–A2'), findsOneWidget);
    expect(find.text('B1–B2'), findsOneWidget);
    expect(find.text('C1–C2'), findsOneWidget);

    // Launch Beginner flashcards directly from controller helper
    controller.openFlashcards(difficulty: controller.allPairs.first.difficulty);
    await tester.pumpAndSettle();
    expect(find.text('Card 1 of 28'), findsOneWidget);
  });

  testWidgets('Interactive 4-option MCQ quiz presents A-D choices and feedback',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4-Option MCQ'), findsOneWidget);
    await tester.tap(find.text('Start Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
    expect(find.text('Show meaning hint'), findsOneWidget);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();

    expect(find.text('Next Question'), findsOneWidget);
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 10'), findsOneWidget);
  });

  testWidgets('Drag & Match game launches from Quiz hub with two columns',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Drag & Match Game'), findsOneWidget);
    await tester.tap(find.text('Drag & Match Game'));
    await tester.pumpAndSettle();

    expect(find.text('Drag & Match'), findsOneWidget);
    expect(find.text('WORD'), findsOneWidget);
    expect(find.text('OPPOSITE'), findsOneWidget);
    expect(find.text('0/6'), findsOneWidget);
  });

  testWidgets('Fill in the Blanks opens with Word Bank and Type Answer modes',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fill in the Blanks'), findsOneWidget);
    await tester.tap(find.text('Fill in the Blanks'));
    await tester.pumpAndSettle();

    expect(find.text('Blank 1 of 8'), findsOneWidget);
    expect(find.text('Word Bank'), findsOneWidget);
    expect(find.text('Type Answer'), findsOneWidget);

    await tester.tap(find.text('Type Answer'));
    await tester.pumpAndSettle();
    expect(find.text('Check Answer'), findsOneWidget);
  });

  testWidgets('Word Scramble launches and supports revealing the opposite word',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Word Scramble Game'), findsOneWidget);
    await tester.tap(find.text('Word Scramble Game'));
    await tester.pumpAndSettle();

    expect(find.text('Scramble 1 of 8'), findsOneWidget);
    expect(find.text('Shuffle'), findsOneWidget);
    expect(find.text('Hint'), findsOneWidget);
    expect(find.text('Reveal word'), findsOneWidget);

    await tester.tap(find.text('Reveal word'));
    await tester.pumpAndSettle();
    expect(find.text('Next Word'), findsOneWidget);
  });

  testWidgets('True or False quiz renders bold TRUE/FALSE choices and feedback',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('True or False'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('TRUE'), findsOneWidget);
    expect(find.text('FALSE'), findsOneWidget);
    expect(find.text('They are opposites'), findsOneWidget);
    expect(find.text('Not opposites'), findsOneWidget);

    await tester.tap(find.text('TRUE'));
    await tester.pumpAndSettle();
    expect(find.text('Next Question'), findsOneWidget);
  });

  testWidgets('Timed Quiz shows countdown timer and tracks score points',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Timed Quiz Challenge'));
    await tester.pumpAndSettle();

    expect(find.text('10s Fast'), findsOneWidget);
    expect(find.text('15s Normal'), findsOneWidget);
    expect(find.text('20s Relaxed'), findsOneWidget);
    expect(find.text('Start Timed Quiz'), findsOneWidget);

    await tester.tap(find.text('Start Timed Quiz'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('15s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('13s'), findsOneWidget);
  });

  testWidgets('Detailed Result screen shows scores, filters, and mistakes',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.setTab(3);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Run a short 5-question quiz
    await tester.tap(find.text('5 Qs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Quiz'));
    await tester.pumpAndSettle();

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(i == 4 ? 'See Results' : 'Next Question'),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('Performance Breakdown'), findsOneWidget);
    expect(find.text('Detailed Review'), findsOneWidget);
    expect(find.textContaining('All (5)'), findsOneWidget);
    expect(find.textContaining('Correct ('), findsOneWidget);
    expect(find.textContaining('Mistakes ('), findsOneWidget);
  });

  testWidgets('Saved favourites support search, Undo removal, and Quiz Saved',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.saveMultiple(const <String>['ev_01', 'em_01']);
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved (2)'), findsOneWidget);
    expect(find.text('Study Saved'), findsOneWidget);
    expect(find.text('Quiz Saved'), findsOneWidget);

    // Search inside favourites (scoped to SavedScreen since IndexedStack keeps other tabs mounted)
    await tester.enterText(
      find.descendant(
        of: find.byType(SavedScreen),
        matching: find.byType(TextField),
      ),
      'happy',
    );
    await tester.pumpAndSettle();
    expect(find.text('Happy'), findsOneWidget);
    expect(find.text('Hot'), findsNothing);

    // Remove favourite and restore via Undo snackbar
    await tester.tap(
      find.descendant(
        of: find.byType(SavedScreen),
        matching: find.byTooltip('Remove bookmark'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.isSaved('em_01'), isFalse);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(controller.isSaved('em_01'), isTrue);
  });

  testWidgets('Learning History tracks studied words and completed quizzes',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    controller.recordWordStudied('ev_01', source: StudySource.flashcards);
    controller.recordWordStudied('ev_01', source: StudySource.detail);
    controller.recordQuizResult(
      QuizResult(
        id: 'qr_1',
        completedAt: DateTime.now(),
        mode: QuizMode.wordToOpposite,
        correctCount: 8,
        totalCount: 10,
        categoryFilter: 'Daily Life',
        isTimed: true,
        scorePoints: 1080,
        secondsPerQuestion: 15,
        answers: const <QuizAnswerRecord>[],
      ),
    );
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('History (2)'), findsOneWidget);
    await tester.tap(find.text('History (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Timeline'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Words (1)'), findsOneWidget);
    expect(find.text('Quizzes (1)'), findsOneWidget);
    expect(find.text('2x'), findsOneWidget);
    expect(find.text('1080 pts'), findsOneWidget);

    await tester.tap(find.text('Words (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('1080 pts'), findsNothing);
  });

  testWidgets('TTS pronunciation buttons speak words, slow mode, and examples',
      (tester) async {
    final speech = _FakeSpeechService();
    final controller = OpporController(
      repository: _InMemoryOppositeRepository(),
      speechService: speech,
    );
    await controller.initialize();
    controller.toggleSaved('ev_01');
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hot'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hear Pair'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(speech.spoken.last, 'Hot. Opposite: Cold');

    await tester.tap(find.text('Slow "Cold"'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(speech.spoken.last, 'Cold');
    expect(speech.lastSlow, isTrue);

    // Flush delayed timers inside speakText/snackbar cleanly.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Saved favourites support search, Undo removal, and Quiz Saved',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    controller.saveMultiple(const <String>['ev_01', 'em_01']);
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved (2)'), findsOneWidget);
    expect(find.text('Study Saved'), findsOneWidget);
    expect(find.text('Quiz Saved'), findsOneWidget);

    // Search inside favourites (scoped to SavedScreen since IndexedStack keeps other tabs mounted)
    await tester.enterText(
      find.descendant(
        of: find.byType(SavedScreen),
        matching: find.byType(TextField),
      ),
      'happy',
    );
    await tester.pumpAndSettle();
    expect(find.text('Happy'), findsOneWidget);
    expect(find.text('Hot'), findsNothing);

    // Remove favourite and restore via Undo snackbar
    await tester.tap(
      find.descendant(
        of: find.byType(SavedScreen),
        matching: find.byTooltip('Remove bookmark'),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.isSaved('em_01'), isFalse);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(controller.isSaved('em_01'), isTrue);
  });

  testWidgets('Learning History tracks studied words and completed quizzes',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    controller.recordWordStudied('ev_01', source: StudySource.flashcards);
    controller.recordWordStudied('ev_01', source: StudySource.detail);
    controller.recordQuizResult(
      QuizResult(
        id: 'qr_1',
        completedAt: DateTime.now(),
        mode: QuizMode.wordToOpposite,
        correctCount: 8,
        totalCount: 10,
        categoryFilter: 'Daily Life',
        isTimed: true,
        scorePoints: 1080,
        secondsPerQuestion: 15,
        answers: const <QuizAnswerRecord>[],
      ),
    );
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('History (2)'), findsOneWidget);
    await tester.tap(find.text('History (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Timeline'), findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Words (1)'), findsOneWidget);
    expect(find.text('Quizzes (1)'), findsOneWidget);
    expect(find.text('2x'), findsOneWidget);
    expect(find.text('1080 pts'), findsOneWidget);

    await tester.tap(find.text('Words (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('1080 pts'), findsNothing);
  });

  testWidgets('TTS pronunciation buttons speak words, slow mode, and examples',
      (tester) async {
    final speech = _FakeSpeechService();
    final controller = OpporController(
      repository: _InMemoryOppositeRepository(),
      speechService: speech,
    );
    await controller.initialize();
    controller.toggleSaved('ev_01');
    controller.setTab(4);

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hot'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hear Pair'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(speech.spoken.last, 'Hot. Opposite: Cold');

    await tester.tap(find.text('Slow "Cold"'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(speech.spoken.last, 'Cold');
    expect(speech.lastSlow, isTrue);

    // Flush delayed timers inside speakText/snackbar cleanly.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Profile shows achievements, themes, reminders, Leaderboard & Admin',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();
    await controller.continueAsGuest();

    await tester.pumpWidget(
      OpporApp(
        controller: controller,
        showSplash: false,
        showOnboarding: false,
        showAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Profile from Home header avatar
    await tester.tap(find.byTooltip('Open profile, themes & achievements'));
    await tester.pumpAndSettle();

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('Appearance & Color Themes'), findsOneWidget);
    expect(find.text('Daily Reminders & Motivation'), findsOneWidget);
    expect(find.text('Offline Local Database'), findsOneWidget);

    // Switch color theme palette
    await tester.tap(find.text('Emerald Grove'));
    await tester.pumpAndSettle();
    expect(controller.colorPalette, AppColorPalette.emerald);

    // Open Leaderboard
    await tester.tap(find.text('Leaderboard'));
    await tester.pumpAndSettle();
    expect(find.text('All Rankings'), findsOneWidget);
    expect(find.text('YOU'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Admin Dashboard
    await tester.tap(find.text('Admin CMS'));
    await tester.pumpAndSettle();
    expect(find.text('Admin Dashboard'), findsOneWidget);
    expect(find.text('Words (72)'), findsOneWidget);
    expect(find.text('Content & DB'), findsOneWidget);
  });
}

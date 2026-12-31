import 'package:flutter_test/flutter_test.dart';
import 'package:oppor/app.dart';
import 'package:oppor/data/datasources/opposite_words_local_data.dart';
import 'package:oppor/domain/entities/opposite_pair.dart';
import 'package:oppor/domain/entities/quiz_result.dart';
import 'package:oppor/domain/repositories/opposite_repository.dart';
import 'package:oppor/presentation/controllers/oppor_controller.dart';

class _InMemoryOppositeRepository implements OppositeRepository {
  Set<String> _saved = <String>{};
  Set<String> _mastered = <String>{};
  List<QuizResult> _history = <QuizResult>[];
  int _dailyGoal = 8;
  int _reviewedToday = 0;
  String _lastDate = '';
  int _streakDays = 0;
  String _theme = 'system';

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
  testWidgets('Splash screen displays Oppora branding and transitions to app',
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
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
  });

  testWidgets('OPPOR app shell renders navigation and switches tabs',
      (tester) async {
    final controller =
        OpporController(repository: _InMemoryOppositeRepository());
    await controller.initialize();

    await tester.pumpWidget(
      OpporApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('OPPOR'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Flashcards'), findsWidgets);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Opposites'), findsOneWidget);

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
      OpporApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    expect(find.text('Saved (1)'), findsOneWidget);
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('Cold'), findsOneWidget);
  });
}

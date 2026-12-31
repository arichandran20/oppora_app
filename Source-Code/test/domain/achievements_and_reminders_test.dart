import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oppor/core/theme/app_theme.dart';
import 'package:oppor/domain/entities/achievement.dart';
import 'package:oppor/domain/entities/custom_question.dart';
import 'package:oppor/domain/entities/reminder_settings.dart';
import 'package:oppor/domain/entities/study_stats.dart';
import 'package:oppor/domain/entities/word_enums.dart';

void main() {
  group('AchievementCalculator', () {
    test('unlocks earned achievements based on progress and quiz scores', () {
      const stats = StudyStats(
        totalPairs: 72,
        savedCount: 10,
        masteredCount: 6,
        reviewedToday: 5,
        dailyGoal: 8,
        streakDays: 3,
        quizzesTaken: 2,
        averageAccuracy: 0.92,
      );

      final list = AchievementCalculator.evaluate(
        stats: stats,
        totalScorePoints: 1800,
        bestQuizPercentage: 95,
        studiedWordsCount: 6,
      );

      final byId = <String, Achievement>{for (final a in list) a.id: a};
      expect(byId['first_pair']!.isUnlocked, isTrue);
      expect(byId['master_5']!.isUnlocked, isTrue);
      expect(byId['master_20']!.isUnlocked, isFalse);
      expect(byId['first_quiz']!.isUnlocked, isTrue);
      expect(byId['sharp_shooter']!.isUnlocked, isTrue);
      expect(byId['streak_3']!.isUnlocked, isTrue);
      expect(byId['collector_10']!.isUnlocked, isTrue);
    });
  });

  group('ReminderSettings & MotivationalQuotes', () {
    test('formats time cleanly and round-trips JSON', () {
      const settings = ReminderSettings(enabled: true, hour: 19, minute: 5);
      expect(settings.formattedTime, '7:05 PM');

      final restored = ReminderSettings.fromJson(settings.toJson());
      expect(restored.hour, 19);
      expect(restored.minute, 5);
      expect(restored.enabled, isTrue);
      expect(MotivationalQuotes.forToday(), isNotEmpty);
    });
  });

  group('CustomQuestion & AppColorPalette', () {
    test('round-trips CustomQuestion JSON accurately', () {
      const q = CustomQuestion(
        id: 'cq_1',
        prompt: 'Opposite of Strong?',
        options: <String>['Weak', 'Firm', 'Fast', 'Tall'],
        correctIndex: 0,
        explanation: 'Weak is the opposite of Strong.',
        category: WordCategory.everyday,
        difficulty: DifficultyLevel.beginner,
      );

      final restored = CustomQuestion.fromJson(q.toJson());
      expect(restored.prompt, 'Opposite of Strong?');
      expect(restored.correctAnswer, 'Weak');
      expect(restored.options.length, 4);
    });

    test('builds light and dark ThemeData for every color palette', () {
      for (final palette in AppColorPalette.values) {
        final light = AppTheme.build(
          palette: palette,
          brightness: Brightness.light,
        );
        final dark = AppTheme.build(
          palette: palette,
          brightness: Brightness.dark,
        );
        expect(light.colorScheme.brightness, Brightness.light);
        expect(dark.colorScheme.brightness, Brightness.dark);
        expect(light.extension<OpporColors>(), isNotNull);
        expect(dark.extension<OpporColors>(), isNotNull);
      }
    });
  });
}

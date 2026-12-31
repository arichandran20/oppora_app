import 'package:material_ui/material_ui.dart';

import '../../domain/entities/word_enums.dart';

extension WordCategoryVisuals on WordCategory {
  IconData get icon {
    return switch (this) {
      WordCategory.emotions => Icons.sentiment_satisfied_alt_outlined,
      WordCategory.actions => Icons.bolt_outlined,
      WordCategory.nature => Icons.park_outlined,
      WordCategory.academic => Icons.school_outlined,
      WordCategory.everyday => Icons.home_outlined,
      WordCategory.time => Icons.schedule_outlined,
    };
  }

  Color accentColor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (this) {
      WordCategory.everyday =>
        isDark ? const Color(0xFF9FB4FF) : const Color(0xFF3347C8),
      WordCategory.emotions =>
        isDark ? const Color(0xFFFF9B84) : const Color(0xFFD95338),
      WordCategory.actions =>
        isDark ? const Color(0xFFF3B85A) : const Color(0xFFC47A12),
      WordCategory.time =>
        isDark ? const Color(0xFFC5A3FF) : const Color(0xFF6B3EC7),
      WordCategory.academic =>
        isDark ? const Color(0xFF6ED0F2) : const Color(0xFF0E7490),
      WordCategory.nature =>
        isDark ? const Color(0xFF5ED4AD) : const Color(0xFF118A68),
    };
  }
}

extension DifficultyLevelVisuals on DifficultyLevel {
  String get cefrBand {
    return switch (this) {
      DifficultyLevel.beginner => 'A1–A2',
      DifficultyLevel.intermediate => 'B1–B2',
      DifficultyLevel.advanced => 'C1–C2',
    };
  }

  IconData get icon {
    return switch (this) {
      DifficultyLevel.beginner => Icons.spa_outlined,
      DifficultyLevel.intermediate => Icons.trending_up_rounded,
      DifficultyLevel.advanced => Icons.workspace_premium_outlined,
    };
  }

  String get learningFocus {
    return switch (this) {
      DifficultyLevel.beginner =>
        'Essential everyday opposites for confident basics.',
      DifficultyLevel.intermediate =>
        'Expressive contrasts for natural B1–B2 fluency.',
      DifficultyLevel.advanced =>
        'Nuanced academic and formal pairs for mastery.',
    };
  }

  Color accentColor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (this) {
      DifficultyLevel.beginner =>
        isDark ? const Color(0xFF5ED4AD) : const Color(0xFF118A68),
      DifficultyLevel.intermediate =>
        isDark ? const Color(0xFFF3B85A) : const Color(0xFFC47A12),
      DifficultyLevel.advanced =>
        isDark ? const Color(0xFFFF9B84) : const Color(0xFFD95338),
    };
  }
}

extension QuizModeVisuals on QuizMode {
  IconData get icon {
    return switch (this) {
      QuizMode.mixed => Icons.auto_awesome_outlined,
      QuizMode.wordToOpposite => Icons.compare_arrows_rounded,
      QuizMode.fillInBlank => Icons.edit_note_rounded,
      QuizMode.trueFalse => Icons.fact_check_outlined,
    };
  }
}

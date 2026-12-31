import 'package:material_ui/material_ui.dart';

import '../../domain/entities/word_enums.dart';

extension WordCategoryVisuals on WordCategory {
  IconData get icon {
    return switch (this) {
      WordCategory.everyday => Icons.wb_sunny_outlined,
      WordCategory.emotions => Icons.sentiment_satisfied_alt_outlined,
      WordCategory.actions => Icons.bolt_outlined,
      WordCategory.time => Icons.schedule_outlined,
      WordCategory.academic => Icons.school_outlined,
      WordCategory.nature => Icons.park_outlined,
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

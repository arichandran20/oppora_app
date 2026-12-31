import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/word_enums.dart';

class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({
    super.key,
    required this.level,
    this.compact = false,
  });

  final DifficultyLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final (Color fg, Color bg) = switch (level) {
      DifficultyLevel.beginner => (oppor.success, oppor.successContainer),
      DifficultyLevel.intermediate => (oppor.warning, oppor.warningContainer),
      DifficultyLevel.advanced => (oppor.oppositeAccent, oppor.oppositeContainer),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Text(
        level.label,
        style: context.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

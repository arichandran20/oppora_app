import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';

/// Side-by-side visual contrast banner comparing a word and its opposite.
class WordComparisonBanner extends StatelessWidget {
  const WordComparisonBanner({
    super.key,
    required this.pair,
    this.compact = false,
  });

  final OppositePair pair;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final padding = compact ? AppConstants.spaceSm : AppConstants.spaceMd;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: oppor.wordContainer,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WORD',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: oppor.wordAccent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pair.word,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (compact
                          ? context.textTheme.titleLarge
                          : context.textTheme.headlineSmall)
                      ?.copyWith(
                    color: oppor.onWordContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 2),
                  Text(
                    pair.wordPhonetic,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: oppor.onWordContainer.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceXs),
          child: Container(
            width: compact ? 32 : 38,
            height: compact ? 32 : 38,
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              shape: BoxShape.circle,
              border: Border.all(color: oppor.cardBorder),
            ),
            child: Icon(
              Icons.compare_arrows_rounded,
              size: compact ? 18 : 20,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: oppor.oppositeContainer,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OPPOSITE',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: oppor.oppositeAccent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pair.opposite,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (compact
                          ? context.textTheme.titleLarge
                          : context.textTheme.headlineSmall)
                      ?.copyWith(
                    color: oppor.onOppositeContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(height: 2),
                  Text(
                    pair.oppositePhonetic,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: oppor.onOppositeContainer.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import 'difficulty_badge.dart';

/// Reusable card displaying an opposite pair with metadata, contextual example,
/// bookmark toggle, and mastery indicator.
class OppositePairCard extends StatelessWidget {
  const OppositePairCard({
    super.key,
    required this.pair,
    required this.isSaved,
    required this.isMastered,
    required this.onTap,
    required this.onToggleSaved,
    this.onSpeak,
    this.showExample = true,
    this.matchReasonLabel,
  });

  final OppositePair pair;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final VoidCallback? onSpeak;
  final bool showExample;
  final String? matchReasonLabel;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final baseExampleStyle = context.textTheme.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
          height: 1.4,
        ) ??
        const TextStyle();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: word + IPA ↔ opposite + IPA + bookmark action
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            Text(
                              pair.word,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.wordAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Icon(
                              Icons.compare_arrows_rounded,
                              size: 16,
                              color: context.colors.onSurfaceVariant,
                            ),
                            Text(
                              pair.opposite,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.oppositeAccent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pair.wordPhonetic}  •  ${pair.oppositePhonetic}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onSpeak != null)
                    IconButton(
                      tooltip: 'Hear pronunciation',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: onSpeak,
                      icon: Icon(
                        Icons.volume_up_outlined,
                        size: 20,
                        color: oppor.wordAccent,
                      ),
                    ),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: onToggleSaved,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      size: 21,
                      color: isSaved
                          ? oppor.wordAccent
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Both concise meanings for quick comparison
              Text.rich(
                TextSpan(
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurface,
                    height: 1.38,
                  ),
                  children: [
                    TextSpan(
                      text: '${pair.partOfSpeech.abbreviation} ${pair.word}: ',
                      style: TextStyle(
                        color: oppor.wordAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: pair.wordDefinition),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text.rich(
                TextSpan(
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.38,
                  ),
                  children: [
                    TextSpan(
                      text: '${pair.opposite}: ',
                      style: TextStyle(
                        color: oppor.oppositeAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(text: pair.oppositeDefinition),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (showExample) ...[
                const SizedBox(height: AppConstants.spaceSm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceSm,
                    vertical: AppConstants.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REAL-LIFE EXAMPLES',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        buildHighlightedSentence(
                          text: '• "${pair.wordExample}"',
                          target: pair.word,
                          baseStyle: baseExampleStyle,
                          highlightStyle: baseExampleStyle.copyWith(
                            color: oppor.wordAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        buildHighlightedSentence(
                          text: '• "${pair.oppositeExample}"',
                          target: pair.opposite,
                          baseStyle: baseExampleStyle,
                          highlightStyle: baseExampleStyle.copyWith(
                            color: oppor.oppositeAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppConstants.spaceSm),
              // Footer badges
              Row(
                children: [
                  DifficultyBadge(level: pair.difficulty, compact: true),
                  const SizedBox(width: AppConstants.spaceXs),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerHighest
                            .withValues(alpha: 0.55),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Text(
                        pair.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (matchReasonLabel != null) ...[
                    const SizedBox(width: AppConstants.spaceXs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: oppor.wordContainer,
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Text(
                        matchReasonLabel!,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: oppor.wordAccent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (isMastered)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 16,
                          color: oppor.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Mastered',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: oppor.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

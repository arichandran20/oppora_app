import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import 'difficulty_badge.dart';

/// Interactive 3D flipping flashcard for studying English opposite pairs.
class StudyFlashcard extends StatelessWidget {
  const StudyFlashcard({
    super.key,
    required this.pair,
    required this.isFlipped,
    required this.showHint,
    required this.isSaved,
    required this.isMastered,
    required this.onFlip,
    required this.onToggleHint,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isFlipped;
  final bool showHint;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onFlip;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isFlipped ? 1.0 : 0.0),
        duration: AppConstants.flipDuration,
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) {
          final angle = value * math.pi;
          final showBack = value >= 0.5;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle);

          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _CardBack(
                      pair: pair,
                      isSaved: isSaved,
                      isMastered: isMastered,
                      onToggleSaved: onToggleSaved,
                    ),
                  )
                : _CardFront(
                    pair: pair,
                    showHint: showHint,
                    isSaved: isSaved,
                    isMastered: isMastered,
                    onToggleHint: onToggleHint,
                    onToggleSaved: onToggleSaved,
                  ),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({
    required this.pair,
    required this.showHint,
    required this.isSaved,
    required this.isMastered,
    required this.onToggleHint,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool showHint;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        side: BorderSide(color: oppor.wordAccent.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceXl),
        child: Column(
          children: [
            Row(
              children: [
                DifficultyBadge(level: pair.difficulty),
                const SizedBox(width: AppConstants.spaceXs),
                if (isMastered)
                  Icon(Icons.verified_rounded, size: 18, color: oppor.success),
                const Spacer(),
                IconButton(
                  tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                  onPressed: onToggleSaved,
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    color: isSaved
                        ? oppor.wordAccent
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: oppor.wordContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
              ),
              child: Text(
                'FIND THE OPPOSITE  •  ${pair.partOfSpeech.abbreviation.toUpperCase()}',
                style: context.textTheme.labelSmall?.copyWith(
                  color: oppor.wordAccent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Text(
              pair.word,
              textAlign: TextAlign.center,
              style: context.textTheme.displaySmall?.copyWith(
                color: context.colors.onSurface,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              pair.wordPhonetic,
              style: context.textTheme.titleMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),
            AnimatedSwitcher(
              duration: AppConstants.fastDuration,
              child: showHint
                  ? Container(
                      key: const ValueKey<String>('hint-open'),
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      decoration: BoxDecoration(
                        color: oppor.wordContainer.withValues(alpha: 0.55),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusMd),
                      ),
                      child: Column(
                        children: [
                          Text(
                            pair.wordDefinition,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Starts with "${pair.opposite[0].toUpperCase()}..." (${pair.opposite.length} letters)',
                            style: context.textTheme.labelMedium?.copyWith(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    )
                  : TextButton.icon(
                      key: const ValueKey<String>('hint-closed'),
                      onPressed: onToggleHint,
                      icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                      label: const Text('Show hint'),
                    ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Tap card to reveal opposite',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({
    required this.pair,
    required this.isSaved,
    required this.isMastered,
    required this.onToggleSaved,
  });

  final OppositePair pair;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final exampleStyle = context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface,
          height: 1.45,
        ) ??
        const TextStyle();

    return Card(
      elevation: 0,
      color: oppor.oppositeContainer.withValues(alpha: 0.42),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        side: BorderSide(
          color: oppor.oppositeAccent.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceXl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: oppor.oppositeContainer,
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                    ),
                    child: Text(
                      'OPPOSITE OF ${pair.word.toUpperCase()}',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: oppor.oppositeAccent,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                    onPressed: onToggleSaved,
                    icon: Icon(
                      isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      color: isSaved
                          ? oppor.oppositeAccent
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Text(
                pair.opposite,
                textAlign: TextAlign.center,
                style: context.textTheme.displaySmall?.copyWith(
                  color: oppor.onOppositeContainer,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                pair.oppositePhonetic,
                style: context.textTheme.titleMedium?.copyWith(
                  color: oppor.onOppositeContainer.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Text(
                pair.oppositeDefinition,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(color: oppor.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXAMPLE SENTENCE',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: oppor.oppositeAccent,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      buildHighlightedSentence(
                        text: '"${pair.oppositeExample}"',
                        target: pair.opposite,
                        baseStyle: exampleStyle,
                        highlightStyle: exampleStyle.copyWith(
                          color: oppor.oppositeAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.tips_and_updates_outlined,
                          size: 16,
                          color: oppor.warning,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            pair.usageTip,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Text(
                'Tap card to flip back',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

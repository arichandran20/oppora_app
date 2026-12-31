import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import 'category_visuals.dart';
import 'difficulty_badge.dart';

/// Interactive 3D flipping flashcard with mid-flip scale lift, depth shadow,
/// hint reveal, both-sides example comparison, and swipe-grade overlay stamps.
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
    this.onSpeak,
    this.swipeProgress = 0.0,
  });

  final OppositePair pair;
  final bool isFlipped;
  final bool showHint;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onFlip;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleSaved;
  final ValueChanged<String>? onSpeak;

  /// Normalized horizontal drag in `[-1.0, 1.0]`:
  /// positive → "Got It!", negative → "Still Learning".
  final double swipeProgress;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return GestureDetector(
      onTap: onFlip,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isFlipped ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) {
          final clamped = value.clamp(0.0, 1.0);
          final angle = value * math.pi;
          final showBack = clamped >= 0.5;

          // Subtle scale lift at the midpoint of the flip for crisp 3D depth.
          final lift = 1.0 + math.sin(clamped * math.pi) * 0.045;
          final shadowBlur = 14.0 + math.sin(clamped * math.pi) * 18.0;

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0014)
            ..multiply(Matrix4.diagonal3Values(lift, lift, 1.0))
            ..rotateY(angle);

          final cardFace = showBack
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: _CardBack(
                    pair: pair,
                    isSaved: isSaved,
                    isMastered: isMastered,
                    onToggleSaved: onToggleSaved,
                    onSpeak: onSpeak,
                  ),
                )
              : _CardFront(
                  pair: pair,
                  showHint: showHint,
                  isSaved: isSaved,
                  isMastered: isMastered,
                  onToggleHint: onToggleHint,
                  onToggleSaved: onToggleSaved,
                  onSpeak: onSpeak,
                );

          final stampOpacity = swipeProgress.abs().clamp(0.0, 1.0);
          final isSwipeRight = swipeProgress > 0;

          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: (showBack ? oppor.oppositeAccent : oppor.wordAccent)
                        .withValues(alpha: 0.14),
                    blurRadius: shadowBlur,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  cardFace,
                  if (stampOpacity > 0.06)
                    IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusXl),
                          color: (isSwipeRight ? oppor.success : oppor.warning)
                              .withValues(alpha: stampOpacity * 0.18),
                          border: Border.all(
                            color: (isSwipeRight ? oppor.success : oppor.warning)
                                .withValues(alpha: stampOpacity * 0.85),
                            width: 2.5,
                          ),
                        ),
                        child: Align(
                          alignment: isSwipeRight
                              ? Alignment.topLeft
                              : Alignment.topRight,
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            child: Opacity(
                              opacity: stampOpacity,
                              child: Transform.rotate(
                                angle: isSwipeRight ? -0.18 : 0.18,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSwipeRight
                                        ? oppor.success
                                        : oppor.warning,
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusSm,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isSwipeRight
                                            ? Icons.check_rounded
                                            : Icons.replay_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        isSwipeRight ? 'GOT IT!' : 'REVIEW',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.0,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
    this.onSpeak,
  });

  final OppositePair pair;
  final bool showHint;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onToggleHint;
  final VoidCallback onToggleSaved;
  final ValueChanged<String>? onSpeak;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final brightness = Theme.of(context).brightness;
    final catColor = pair.category.accentColor(brightness);

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        side: BorderSide(
          color: oppor.wordAccent.withValues(alpha: 0.28),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          // Subtle decorative corner arc
          Positioned(
            top: -54,
            right: -54,
            child: IgnorePointer(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: oppor.wordContainer.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            child: Column(
              children: [
                // Top metadata row
                Row(
                  children: [
                    DifficultyBadge(level: pair.difficulty),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: catColor.withValues(alpha: 0.12),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(pair.category.icon, size: 13, color: catColor),
                          const SizedBox(width: 4),
                          Text(
                            pair.category.label,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isMastered) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.verified_rounded,
                        size: 18,
                        color: oppor.success,
                      ),
                    ],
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: oppor.wordContainer,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusPill),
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
                  style: context.textTheme.displayMedium?.copyWith(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      pair.wordPhonetic,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (onSpeak != null) ...[
                      const SizedBox(width: 6),
                      IconButton.filledTonal(
                        tooltip: 'Hear pronunciation of ${pair.word}',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => onSpeak!(pair.word),
                        style: IconButton.styleFrom(
                          backgroundColor: oppor.wordContainer,
                          foregroundColor: oppor.wordAccent,
                        ),
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppConstants.spaceLg),
                AnimatedSwitcher(
                  duration: AppConstants.fastDuration,
                  child: showHint
                      ? Container(
                          key: const ValueKey<String>('hint-open'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppConstants.spaceMd),
                          decoration: BoxDecoration(
                            color: oppor.wordContainer.withValues(alpha: 0.6),
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMd),
                            border: Border.all(
                              color: oppor.wordAccent.withValues(alpha: 0.2),
                            ),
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
                                'Starts with "${pair.opposite[0].toUpperCase()}..."  •  ${pair.opposite.length} letters',
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: oppor.wordAccent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        )
                      : OutlinedButton.icon(
                          key: const ValueKey<String>('hint-closed'),
                          onPressed: onToggleHint,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            side: BorderSide(
                              color: oppor.wordAccent.withValues(alpha: 0.35),
                            ),
                          ),
                          icon: Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 17,
                            color: oppor.wordAccent,
                          ),
                          label: Text(
                            'Need a hint?',
                            style: TextStyle(color: oppor.wordAccent),
                          ),
                        ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.touch_app_outlined,
                      size: 15,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Tap to flip  •  Swipe left/right to grade',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
    this.onSpeak,
  });

  final OppositePair pair;
  final bool isSaved;
  final bool isMastered;
  final VoidCallback onToggleSaved;
  final ValueChanged<String>? onSpeak;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final exampleStyle = context.textTheme.bodySmall?.copyWith(
          color: context.colors.onSurface,
          height: 1.42,
        ) ??
        const TextStyle();

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF211B1D)
          : const Color(0xFFFFF8F6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        side: BorderSide(
          color: oppor.oppositeAccent.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -56,
            left: -56,
            child: IgnorePointer(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: oppor.oppositeContainer.withValues(alpha: 0.65),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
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
                          '${pair.word.toUpperCase()}  →  OPPOSITE',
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
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    pair.opposite,
                    textAlign: TextAlign.center,
                    style: context.textTheme.displaySmall?.copyWith(
                      color: oppor.oppositeAccent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        pair.oppositePhonetic,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (onSpeak != null) ...[
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          tooltip: 'Hear pronunciation of ${pair.opposite}',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onSpeak!(pair.opposite),
                          style: IconButton.styleFrom(
                            backgroundColor: oppor.oppositeContainer,
                            foregroundColor: oppor.oppositeAccent,
                          ),
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  Text(
                    pair.oppositeDefinition,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Paired examples box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                      border: Border.all(color: oppor.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EXAMPLES IN CONTEXT',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: oppor.oppositeAccent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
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
                        const SizedBox(height: 5),
                        Text.rich(
                          buildHighlightedSentence(
                            text: '"${pair.wordExample}"',
                            target: pair.word,
                            baseStyle: exampleStyle.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                            highlightStyle: exampleStyle.copyWith(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Divider(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.tips_and_updates_outlined,
                              size: 15,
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

                  if (pair.oppositeSynonyms.isNotEmpty) ...[
                    const SizedBox(height: AppConstants.spaceSm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final syn in pair.oppositeSynonyms)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: oppor.oppositeContainer
                                  .withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              syn,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.oppositeAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    'Tap to flip back',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

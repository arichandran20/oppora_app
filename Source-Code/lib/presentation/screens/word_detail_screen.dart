import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/word_comparison_banner.dart';

/// Opens a full detail view for an [OppositePair] (page push on compact,
/// clean rounded modal/page on wider layouts).
Future<void> showWordDetailScreen({
  required BuildContext context,
  required OpporController controller,
  required OppositePair pair,
  List<OppositePair>? sequence,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => WordDetailScreen(
        controller: controller,
        initialPair: pair,
        sequence: sequence ?? controller.allPairs,
      ),
    ),
  );
}

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.controller,
    required this.initialPair,
    required this.sequence,
  });

  final OpporController controller;
  final OppositePair initialPair;
  final List<OppositePair> sequence;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late int _currentIndex;
  bool _swapped = false;

  @override
  void initState() {
    super.initState();
    final found = widget.sequence.indexWhere((p) => p.id == widget.initialPair.id);
    _currentIndex = found >= 0 ? found : 0;
  }

  OppositePair get _basePair =>
      widget.sequence.isNotEmpty ? widget.sequence[_currentIndex] : widget.initialPair;

  void _step(int delta) {
    final next = _currentIndex + delta;
    if (next < 0 || next >= widget.sequence.length) return;
    setState(() {
      _currentIndex = next;
      _swapped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final basePair = _basePair;
        final pair = _swapped ? basePair.swapped() : basePair;
        final isSaved = widget.controller.isSaved(basePair.id);
        final isMastered = widget.controller.isMastered(basePair.id);
        final oppor = context.opporColors;
        final hasSequence = widget.sequence.length > 1;

        return Scaffold(
          appBar: AppBar(
            title: Text('${basePair.word} ↔ ${basePair.opposite}'),
            actions: [
              IconButton(
                tooltip: 'Swap word order',
                onPressed: () => setState(() => _swapped = !_swapped),
                icon: const Icon(Icons.swap_horiz_rounded),
              ),
              IconButton(
                tooltip: isSaved ? 'Remove from saved' : 'Save word pair',
                onPressed: () {
                  widget.controller.toggleSaved(basePair.id);
                  final nowSaved = widget.controller.isSaved(basePair.id);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          nowSaved
                              ? 'Saved "${basePair.word} ↔ ${basePair.opposite}"'
                              : 'Removed from saved items',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                },
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isSaved ? oppor.wordAccent : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContent(
              maxWidth: 820,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                  AppConstants.spaceLg,
                  AppConstants.space2xl,
                ),
                children: [
                  // Metadata row
                  Wrap(
                    spacing: AppConstants.spaceXs,
                    runSpacing: AppConstants.spaceXs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DifficultyBadge(level: pair.difficulty),
                      _MetaPill(
                        icon: pair.category.icon,
                        label: pair.category.label,
                      ),
                      _MetaPill(
                        icon: Icons.text_fields_rounded,
                        label: pair.partOfSpeech.id[0].toUpperCase() +
                            pair.partOfSpeech.id.substring(1),
                      ),
                      if (isMastered)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: oppor.successContainer,
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 15,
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
                        ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Side-by-side comparison hero
                  WordComparisonBanner(pair: pair),
                  const SizedBox(height: AppConstants.spaceLg),

                  // Responsive side-by-side definitions & examples
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wordCard = _WordMeaningCard(
                        badge: 'WORD',
                        word: pair.word,
                        phonetic: pair.wordPhonetic,
                        definition: pair.wordDefinition,
                        example: pair.wordExample,
                        synonyms: pair.wordSynonyms,
                        accentColor: oppor.wordAccent,
                        containerColor: oppor.wordContainer,
                      );
                      final oppCard = _WordMeaningCard(
                        badge: 'OPPOSITE',
                        word: pair.opposite,
                        phonetic: pair.oppositePhonetic,
                        definition: pair.oppositeDefinition,
                        example: pair.oppositeExample,
                        synonyms: pair.oppositeSynonyms,
                        accentColor: oppor.oppositeAccent,
                        containerColor: oppor.oppositeContainer,
                      );

                      if (constraints.maxWidth >= 640) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: wordCard),
                            const SizedBox(width: AppConstants.spaceMd),
                            Expanded(child: oppCard),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          wordCard,
                          const SizedBox(height: AppConstants.spaceMd),
                          oppCard,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Usage Tip card
                  Card(
                    color: oppor.warningContainer.withValues(alpha: 0.55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                      side: BorderSide(
                        color: oppor.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: oppor.warning.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppConstants.radiusSm),
                            ),
                            child: Icon(
                              Icons.tips_and_updates_rounded,
                              color: oppor.warning,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spaceSm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'USAGE GUIDANCE',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: oppor.warning,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pair.usageTip,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: context.colors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              widget.controller.toggleMastered(basePair.id),
                          style: isMastered
                              ? FilledButton.styleFrom(
                                  backgroundColor: oppor.success,
                                  foregroundColor: Colors.white,
                                )
                              : null,
                          icon: Icon(
                            isMastered
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                          label: Text(
                            isMastered ? 'Mastered' : 'Mark as Mastered',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              widget.controller.toggleSaved(basePair.id),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_add_outlined,
                          ),
                          label: Text(isSaved ? 'Saved' : 'Save Pair'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: hasSequence
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spaceLg,
                      vertical: AppConstants.spaceSm,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      border: Border(
                        top: BorderSide(color: oppor.cardBorder),
                      ),
                    ),
                    child: ResponsiveContent(
                      maxWidth: 820,
                      child: Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed:
                                _currentIndex > 0 ? () => _step(-1) : null,
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Previous'),
                          ),
                          const Spacer(),
                          Text(
                            '${_currentIndex + 1} / ${widget.sequence.length}',
                            style: context.textTheme.labelLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Spacer(),
                          FilledButton.tonalIcon(
                            onPressed: _currentIndex < widget.sequence.length - 1
                                ? () => _step(1)
                                : null,
                            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                            label: const Text('Next'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _WordMeaningCard extends StatelessWidget {
  const _WordMeaningCard({
    required this.badge,
    required this.word,
    required this.phonetic,
    required this.definition,
    required this.example,
    required this.synonyms,
    required this.accentColor,
    required this.containerColor,
  });

  final String badge;
  final String word;
  final String phonetic;
  final String definition;
  final String example;
  final List<String> synonyms;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final exampleStyle = context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurface,
          height: 1.45,
        ) ??
        const TextStyle();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: containerColor,
                    borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  ),
                  child: Text(
                    badge,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceXs),
                Text(
                  phonetic,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Text(
              word,
              style: context.textTheme.headlineSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              definition,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spaceSm),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXAMPLE',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    buildHighlightedSentence(
                      text: '"$example"',
                      target: word,
                      baseStyle: exampleStyle,
                      highlightStyle: exampleStyle.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (synonyms.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                'Similar words',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final syn in synonyms)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: containerColor.withValues(alpha: 0.6),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Text(
                        syn,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colors.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

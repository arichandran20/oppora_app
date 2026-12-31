import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_history_entry.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/word_comparison_banner.dart';

/// Opens a full detail view displaying the selected word with its opposite,
/// meanings, IPA pronunciation guide, contextual examples, and usage tips.
Future<void> showWordDetailScreen({
  required BuildContext context,
  required OpporController controller,
  required OppositePair pair,
  List<OppositePair>? sequence,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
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
  String? _activePronouncedWord;

  @override
  void initState() {
    super.initState();
    final found =
        widget.sequence.indexWhere((p) => p.id == widget.initialPair.id);
    _currentIndex = found >= 0 ? found : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.recordWordStudied(
          _basePair.id,
          source: StudySource.detail,
        );
      }
    });
  }

  OppositePair get _basePair => widget.sequence.isNotEmpty
      ? widget.sequence[_currentIndex]
      : widget.initialPair;

  void _step(int delta) {
    final next = _currentIndex + delta;
    if (next < 0 || next >= widget.sequence.length) return;
    setState(() {
      _currentIndex = next;
      _swapped = false;
      _activePronouncedWord = null;
    });
    widget.controller.recordWordStudied(
      _basePair.id,
      source: StudySource.detail,
    );
  }

  Future<void> _copyToClipboard(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _showPronunciationCue(
    String word,
    String phonetic, {
    bool slow = false,
  }) async {
    setState(() => _activePronouncedWord = word);
    final spoken = await widget.controller.speakText(word, slow: slow);
    if (!mounted) return;

    final stressNote = phonetic.contains('ˈ')
        ? 'Stress the syllable right after ˈ.'
        : 'Pronounce evenly in one crisp beat.';
    final prefix = spoken
        ? (slow ? 'Speaking slowly: ' : 'Speaking: ')
        : 'TTS unavailable — ';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$prefix$word  $phonetic  —  $stressNote'),
          action: SnackBarAction(
            label: 'Copy IPA',
            onPressed: () =>
                _copyToClipboard('$word $phonetic', 'Copied "$word $phonetic"'),
          ),
          duration: const Duration(seconds: 3),
        ),
      );

    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted && _activePronouncedWord == word) {
        setState(() => _activePronouncedWord = null);
      }
    });
  }

  Future<void> _speakExample(String word, String sentence) async {
    await widget.controller.speakText(sentence);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Playing example for "$word"'),
          duration: const Duration(seconds: 2),
        ),
      );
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
                tooltip: 'Copy word pair & meanings',
                onPressed: () => _copyToClipboard(
                  '${pair.word} ${pair.wordPhonetic}: ${pair.wordDefinition}\n'
                  'Opposite — ${pair.opposite} ${pair.oppositePhonetic}: ${pair.oppositeDefinition}',
                  'Copied "${pair.word} ↔ ${pair.opposite}" with meanings',
                ),
                icon: const Icon(Icons.copy_rounded, size: 20),
              ),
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
              maxWidth: 860,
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

                  // Side-by-side comparison hero (Word + IPA ↔ Opposite + IPA)
                  WordComparisonBanner(pair: pair),
                  const SizedBox(height: AppConstants.spaceMd),

                  // Dedicated Pronunciation Guide card with real TTS playback
                  _PronunciationCompareCard(
                    pair: pair,
                    accent: widget.controller.speechAccent,
                    activeWord: _activePronouncedWord,
                    onAccentChanged: widget.controller.setSpeechAccent,
                    onTapWord: (w, p) => _showPronunciationCue(w, p),
                    onTapSlow: (w, p) =>
                        _showPronunciationCue(w, p, slow: true),
                    onHearPair: () => widget.controller.speakPair(pair),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),

                  // Responsive side-by-side meanings, pronunciation & examples
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wordCard = _WordMeaningCard(
                        badge: 'SELECTED WORD',
                        word: pair.word,
                        phonetic: pair.wordPhonetic,
                        definition: pair.wordDefinition,
                        example: pair.wordExample,
                        synonyms: pair.wordSynonyms,
                        accentColor: oppor.wordAccent,
                        containerColor: oppor.wordContainer,
                        isHighlightingSound: _activePronouncedWord == pair.word,
                        onPronounce: () => _showPronunciationCue(
                          pair.word,
                          pair.wordPhonetic,
                        ),
                        onSpeakExample: () =>
                            _speakExample(pair.word, pair.wordExample),
                      );
                      final oppCard = _WordMeaningCard(
                        badge: 'OPPOSITE WORD',
                        word: pair.opposite,
                        phonetic: pair.oppositePhonetic,
                        definition: pair.oppositeDefinition,
                        example: pair.oppositeExample,
                        synonyms: pair.oppositeSynonyms,
                        accentColor: oppor.oppositeAccent,
                        containerColor: oppor.oppositeContainer,
                        isHighlightingSound:
                            _activePronouncedWord == pair.opposite,
                        onPronounce: () => _showPronunciationCue(
                          pair.opposite,
                          pair.oppositePhonetic,
                        ),
                        onSpeakExample: () =>
                            _speakExample(pair.opposite, pair.oppositeExample),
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
                      maxWidth: 860,
                      child: Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed:
                                _currentIndex > 0 ? () => _step(-1) : null,
                            icon:
                                const Icon(Icons.arrow_back_rounded, size: 18),
                            label: const Text('Previous'),
                          ),
                          const Spacer(),
                          Text(
                            '${_currentIndex + 1} / ${widget.sequence.length}',
                            style: context.textTheme.labelLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const Spacer(),
                          FilledButton.tonalIcon(
                            onPressed: _currentIndex < widget.sequence.length - 1
                                ? () => _step(1)
                                : null,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                            ),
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

class _PronunciationCompareCard extends StatelessWidget {
  const _PronunciationCompareCard({
    required this.pair,
    required this.accent,
    required this.activeWord,
    required this.onAccentChanged,
    required this.onTapWord,
    required this.onTapSlow,
    required this.onHearPair,
  });

  final OppositePair pair;
  final SpeechAccent accent;
  final String? activeWord;
  final ValueChanged<SpeechAccent> onAccentChanged;
  final void Function(String word, String phonetic) onTapWord;
  final void Function(String word, String phonetic) onTapSlow;
  final VoidCallback onHearPair;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.record_voice_over_rounded,
                  size: 18,
                  color: oppor.wordAccent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'PRONUNCIATION & AUDIO (TTS)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: oppor.wordAccent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                // Accent toggle chip (US / UK)
                ActionChip(
                  label: Text(accent.shortLabel),
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tooltip: 'Switch pronunciation accent (${accent.label})',
                  onPressed: () => onAccentChanged(
                    accent == SpeechAccent.us
                        ? SpeechAccent.uk
                        : SpeechAccent.us,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Row(
              children: [
                Expanded(
                  child: _PronunciationPillButton(
                    word: pair.word,
                    phonetic: pair.wordPhonetic,
                    accentColor: oppor.wordAccent,
                    containerColor: oppor.wordContainer,
                    isActive: activeWord == pair.word,
                    onTap: () => onTapWord(pair.word, pair.wordPhonetic),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                Expanded(
                  child: _PronunciationPillButton(
                    word: pair.opposite,
                    phonetic: pair.oppositePhonetic,
                    accentColor: oppor.oppositeAccent,
                    containerColor: oppor.oppositeContainer,
                    isActive: activeWord == pair.opposite,
                    onTap: () =>
                        onTapWord(pair.opposite, pair.oppositePhonetic),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onHearPair,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 17),
                  label: const Text('Hear Pair'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onTapSlow(pair.word, pair.wordPhonetic),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.slow_motion_video_rounded, size: 16),
                  label: Text('Slow "${pair.word}"'),
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      onTapSlow(pair.opposite, pair.oppositePhonetic),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.slow_motion_video_rounded, size: 16),
                  label: Text('Slow "${pair.opposite}"'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap any word to hear it aloud (${accent.label}). "ˈ" marks the stressed syllable.',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PronunciationPillButton extends StatelessWidget {
  const _PronunciationPillButton({
    required this.word,
    required this.phonetic,
    required this.accentColor,
    required this.containerColor,
    required this.isActive,
    required this.onTap,
  });

  final String word;
  final String phonetic;
  final Color accentColor;
  final Color containerColor;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? accentColor : containerColor.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceSm,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(
                isActive ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                size: 18,
                color: isActive ? Colors.white : accentColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: isActive ? Colors.white : accentColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      phonetic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: isActive
                            ? Colors.white.withValues(alpha: 0.9)
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
    required this.isHighlightingSound,
    required this.onPronounce,
    required this.onSpeakExample,
  });

  final String badge;
  final String word;
  final String phonetic;
  final String definition;
  final String example;
  final List<String> synonyms;
  final Color accentColor;
  final Color containerColor;
  final bool isHighlightingSound;
  final VoidCallback onPronounce;
  final VoidCallback onSpeakExample;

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
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Pronunciation guide for $word',
                  visualDensity: VisualDensity.compact,
                  onPressed: onPronounce,
                  icon: Icon(
                    isHighlightingSound
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_outlined,
                    size: 20,
                    color: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              word,
              style: context.textTheme.headlineSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              phonetic,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Text(
              'MEANING',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 3),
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
                  Row(
                    children: [
                      Text(
                        'EXAMPLE',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onSpeakExample,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.volume_up_outlined,
                                size: 14,
                                color: accentColor,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Listen',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

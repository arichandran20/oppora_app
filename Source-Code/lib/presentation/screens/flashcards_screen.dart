import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/progress_ring.dart';
import '../widgets/study_flashcard.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  FlashcardDeckFilter _deckFilter = FlashcardDeckFilter.all;
  WordCategory? _categoryFilter;
  List<OppositePair> _deck = const <OppositePair>[];
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _showHint = false;
  bool _shuffleEnabled = false;
  bool _swapDirection = false;
  bool _sessionComplete = false;
  int _sessionMastered = 0;
  int _sessionReviewLater = 0;
  int _lastSeenToken = -1;

  @override
  void initState() {
    super.initState();
    _syncFromControllerIfNeeded(forceRebuild: true);
  }

  void _syncFromControllerIfNeeded({bool forceRebuild = false}) {
    final token = widget.controller.flashcardSessionToken;
    if (forceRebuild || token != _lastSeenToken) {
      _lastSeenToken = token;
      _deckFilter = widget.controller.flashcardDeckFilter;
      _categoryFilter = widget.controller.flashcardCategory;
      _rebuildDeck();
    }
  }

  void _rebuildDeck() {
    final built = widget.controller.buildFlashcardDeck(
      filter: _deckFilter,
      category: _categoryFilter,
      shuffle: _shuffleEnabled,
    );
    _deck = built;
    _currentIndex = 0;
    _isFlipped = false;
    _showHint = false;
    _sessionComplete = false;
    _sessionMastered = 0;
    _sessionReviewLater = 0;
  }

  void _setFilter(FlashcardDeckFilter filter) {
    if (_deckFilter == filter) return;
    setState(() {
      _deckFilter = filter;
      _rebuildDeck();
    });
  }

  void _setCategory(WordCategory? category) {
    if (_categoryFilter == category) return;
    setState(() {
      _categoryFilter = category;
      _rebuildDeck();
    });
  }

  void _toggleShuffle() {
    setState(() {
      _shuffleEnabled = !_shuffleEnabled;
      _rebuildDeck();
    });
  }

  void _markCard({required bool knewIt}) {
    if (_deck.isEmpty || _sessionComplete) return;
    final current = _deck[_currentIndex];

    widget.controller.setMastered(current.id, knewIt);
    widget.controller.recordStudyActivity(count: 1);

    setState(() {
      if (knewIt) {
        _sessionMastered++;
      } else {
        _sessionReviewLater++;
      }

      if (_currentIndex + 1 >= _deck.length) {
        _sessionComplete = true;
      } else {
        _currentIndex++;
        _isFlipped = false;
        _showHint = false;
      }
    });
  }

  void _step(int delta) {
    final next = _currentIndex + delta;
    if (next < 0 || next >= _deck.length) return;
    setState(() {
      _currentIndex = next;
      _isFlipped = false;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // React to deep-link deck updates triggered from Home or Saved screens.
    if (widget.controller.flashcardSessionToken != _lastSeenToken) {
      _syncFromControllerIfNeeded();
    }

    final oppor = context.opporColors;
    final hasCards = _deck.isNotEmpty;
    final progress = hasCards
        ? (_sessionComplete ? 1.0 : (_currentIndex + 1) / _deck.length)
        : 0.0;

    return SafeArea(
      child: ResponsiveContent(
        maxWidth: 760,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                AppConstants.spaceMd,
                AppConstants.spaceLg,
                AppConstants.spaceXs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Flashcards',
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          hasCards
                              ? _sessionComplete
                                  ? 'Session complete!'
                                  : 'Card ${_currentIndex + 1} of ${_deck.length}'
                              : 'Choose a deck to begin',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: _swapDirection
                        ? 'Showing opposite first'
                        : 'Swap card side',
                    onPressed: () =>
                        setState(() => _swapDirection = !_swapDirection),
                    style: _swapDirection
                        ? IconButton.styleFrom(
                            backgroundColor: oppor.wordContainer,
                            foregroundColor: oppor.wordAccent,
                          )
                        : null,
                    icon: const Icon(Icons.swap_horiz_rounded),
                  ),
                  const SizedBox(width: 6),
                  IconButton.outlined(
                    tooltip:
                        _shuffleEnabled ? 'Shuffle enabled' : 'Shuffle deck',
                    onPressed: _toggleShuffle,
                    style: _shuffleEnabled
                        ? IconButton.styleFrom(
                            backgroundColor: oppor.wordContainer,
                            foregroundColor: oppor.wordAccent,
                          )
                        : null,
                    icon: const Icon(Icons.shuffle_rounded),
                  ),
                ],
              ),
            ),

            // Deck selector chips
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceLg,
                ),
                children: [
                  for (final filter in FlashcardDeckFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppConstants.spaceXs),
                      child: ChoiceChip(
                        label: Text(filter.label),
                        selected: _deckFilter == filter,
                        onSelected: (_) => _setFilter(filter),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Category filter bar
            CategoryChipBar(
              selectedCategory: _categoryFilter,
              onSelected: _setCategory,
            ),

            // Progress bar
            if (hasCards)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                  AppConstants.spaceLg,
                  0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: oppor.wordContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _sessionComplete ? oppor.success : oppor.wordAccent,
                    ),
                  ),
                ),
              ),

            // Main study canvas
            Expanded(
              child: !hasCards
                  ? EmptyStateView(
                      icon: Icons.style_outlined,
                      title: 'No flashcards in this deck',
                      message: _deckFilter == FlashcardDeckFilter.saved
                          ? 'Bookmark opposite pairs from Explore to build a custom revision deck.'
                          : 'Try switching to "All Pairs" or clearing the category filter.',
                      actionLabel: 'Show All Pairs',
                      onAction: () {
                        setState(() {
                          _deckFilter = FlashcardDeckFilter.all;
                          _categoryFilter = null;
                          _rebuildDeck();
                        });
                      },
                    )
                  : _sessionComplete
                      ? _SessionCompleteView(
                          total: _deck.length,
                          mastered: _sessionMastered,
                          reviewLater: _sessionReviewLater,
                          onRestart: () => setState(_rebuildDeck),
                          onGoToQuiz: widget.controller.openQuizTab,
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppConstants.spaceLg,
                            AppConstants.spaceMd,
                            AppConstants.spaceLg,
                            AppConstants.spaceMd,
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxHeight: 460),
                                  child: Builder(
                                    builder: (context) {
                                      final basePair = _deck[_currentIndex];
                                      final displayPair = _swapDirection
                                          ? basePair.swapped()
                                          : basePair;

                                      return StudyFlashcard(
                                        key: ValueKey<String>(
                                          '${basePair.id}_$_swapDirection',
                                        ),
                                        pair: displayPair,
                                        isFlipped: _isFlipped,
                                        showHint: _showHint,
                                        isSaved: widget.controller
                                            .isSaved(basePair.id),
                                        isMastered: widget.controller
                                            .isMastered(basePair.id),
                                        onFlip: () => setState(
                                          () => _isFlipped = !_isFlipped,
                                        ),
                                        onToggleHint: () => setState(
                                          () => _showHint = !_showHint,
                                        ),
                                        onToggleSaved: () => widget.controller
                                            .toggleSaved(basePair.id),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppConstants.spaceMd),

                              // Action controls
                              if (_isFlipped)
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _markCard(knewIt: false),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: oppor.warning,
                                          side: BorderSide(
                                            color: oppor.warning
                                                .withValues(alpha: 0.6),
                                          ),
                                          minimumSize: const Size(0, 52),
                                        ),
                                        icon: const Icon(
                                          Icons.replay_rounded,
                                          size: 20,
                                        ),
                                        label: const Text('Still Learning'),
                                      ),
                                    ),
                                    const SizedBox(width: AppConstants.spaceSm),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () =>
                                            _markCard(knewIt: true),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: oppor.success,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(0, 52),
                                        ),
                                        icon: const Icon(
                                          Icons.check_rounded,
                                          size: 20,
                                        ),
                                        label: const Text('Got It!'),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    IconButton.outlined(
                                      tooltip: 'Previous card',
                                      onPressed: _currentIndex > 0
                                          ? () => _step(-1)
                                          : null,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(52, 52),
                                      ),
                                      icon: const Icon(
                                        Icons.chevron_left_rounded,
                                      ),
                                    ),
                                    const SizedBox(width: AppConstants.spaceSm),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () =>
                                            setState(() => _isFlipped = true),
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 52),
                                        ),
                                        icon: const Icon(
                                          Icons.flip_rounded,
                                          size: 20,
                                        ),
                                        label: const Text('Reveal Opposite'),
                                      ),
                                    ),
                                    const SizedBox(width: AppConstants.spaceSm),
                                    IconButton.outlined(
                                      tooltip: 'Next card',
                                      onPressed:
                                          _currentIndex + 1 < _deck.length
                                              ? () => _step(1)
                                              : null,
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(52, 52),
                                      ),
                                      icon: const Icon(
                                        Icons.chevron_right_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionCompleteView extends StatelessWidget {
  const _SessionCompleteView({
    required this.total,
    required this.mastered,
    required this.reviewLater,
    required this.onRestart,
    required this.onGoToQuiz,
  });

  final int total;
  final int mastered;
  final int reviewLater;
  final VoidCallback onRestart;
  final VoidCallback onGoToQuiz;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final ratio = total == 0 ? 0.0 : mastered / total;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spaceXl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProgressRing(
                    progress: ratio,
                    size: 110,
                    strokeWidth: 10,
                    activeColor: oppor.success,
                    trackColor: oppor.successContainer,
                    child: Text(
                      '${(ratio * 100).round()}%',
                      style: context.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: oppor.success,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  Text(
                    'Deck Completed!',
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You reviewed all $total opposite word pairs in this session.',
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          decoration: BoxDecoration(
                            color: oppor.successContainer,
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMd),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$mastered',
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: oppor.success,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'Got It',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.success,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          decoration: BoxDecoration(
                            color: oppor.warningContainer,
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMd),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$reviewLater',
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: oppor.warning,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'To Review',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.warning,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onGoToQuiz,
                      icon: const Icon(Icons.quiz_rounded, size: 18),
                      label: const Text('Test Yourself with a Quiz'),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onRestart,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Study Deck Again'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

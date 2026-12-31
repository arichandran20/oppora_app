import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/progress_ring.dart';

Future<void> showWordScrambleScreen({
  required BuildContext context,
  required OpporController controller,
  WordCategory? initialCategory,
  DifficultyLevel? initialDifficulty,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => WordScrambleScreen(
        controller: controller,
        initialCategory: initialCategory,
        initialDifficulty: initialDifficulty,
      ),
    ),
  );
}

class _LetterTile {
  const _LetterTile({
    required this.id,
    required this.char,
  });

  final int id;
  final String char;
}

/// Interactive Word Scramble game where learners unscramble jumbled letter
/// tiles to reveal the opposite of the displayed English word.
class WordScrambleScreen extends StatefulWidget {
  const WordScrambleScreen({
    super.key,
    required this.controller,
    this.initialCategory,
    this.initialDifficulty,
  });

  final OpporController controller;
  final WordCategory? initialCategory;
  final DifficultyLevel? initialDifficulty;

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  final Random _random = Random();

  WordCategory? _selectedCategory;
  DifficultyLevel? _selectedDifficulty;
  final int _roundSize = 8;

  List<OppositePair> _roundPairs = const <OppositePair>[];
  List<OppositePair> _missedPairs = <OppositePair>[];
  int _currentIndex = 0;

  List<_LetterTile> _poolTiles = <_LetterTile>[];
  List<_LetterTile?> _answerSlots = <_LetterTile?>[];
  Set<int> _lockedSlotIndices = <int>{};
  Set<int> _usedTileIds = <int>{};

  bool _roundSolved = false;
  bool _revealed = false;
  bool _showWrongFlash = false;
  bool _showMeaningHint = false;
  int _hintsUsedThisWord = 0;

  int _score = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _selectedDifficulty = widget.initialDifficulty;
    _startNewGame();
  }

  void _startNewGame({List<OppositePair>? customPairs}) {
    final all = widget.controller.allPairs;
    List<OppositePair> pool;

    if (customPairs != null && customPairs.isNotEmpty) {
      pool = List<OppositePair>.of(customPairs);
    } else {
      pool = all.where((pair) {
        if (_selectedCategory != null && pair.category != _selectedCategory) {
          return false;
        }
        if (_selectedDifficulty != null &&
            pair.difficulty != _selectedDifficulty) {
          return false;
        }
        return true;
      }).toList();
      if (pool.isEmpty) pool = List<OppositePair>.of(all);
    }

    pool.shuffle(_random);
    final chosen = pool
        .take(_roundSize.clamp(1, pool.length))
        .map((p) => _random.nextBool() ? p.swapped() : p)
        .toList();

    setState(() {
      _roundPairs = chosen;
      _missedPairs = <OppositePair>[];
      _currentIndex = 0;
      _score = 0;
      _currentStreak = 0;
      _bestStreak = 0;
      _completed = false;
    });

    _loadWordAt(0);
  }

  OppositePair get _currentPair => _roundPairs[_currentIndex];

  String get _targetWord => _currentPair.opposite.toUpperCase();

  void _loadWordAt(int index) {
    final target = _roundPairs[index].opposite.toUpperCase();
    final chars = target.split('');
    final tiles = List<_LetterTile>.generate(
      chars.length,
      (i) => _LetterTile(id: i, char: chars[i]),
    );

    _shuffleTilesNonIdentical(tiles, target);

    setState(() {
      _currentIndex = index;
      _poolTiles = tiles;
      _answerSlots = List<_LetterTile?>.filled(chars.length, null);
      _lockedSlotIndices = <int>{};
      _usedTileIds = <int>{};
      _roundSolved = false;
      _revealed = false;
      _showWrongFlash = false;
      _showMeaningHint = false;
      _hintsUsedThisWord = 0;
    });
  }

  void _shuffleTilesNonIdentical(List<_LetterTile> tiles, String target) {
    final hasVariety = tiles.map((t) => t.char).toSet().length > 1;
    if (!hasVariety) return;

    for (var attempt = 0; attempt < 12; attempt++) {
      tiles.shuffle(_random);
      final joined = tiles.map((t) => t.char).join();
      if (joined != target) return;
    }
  }

  void _reshuffleRemainingPool() {
    if (_roundSolved) return;
    setState(() {
      final unused =
          _poolTiles.where((t) => !_usedTileIds.contains(t.id)).toList();
      final used =
          _poolTiles.where((t) => _usedTileIds.contains(t.id)).toList();
      unused.shuffle(_random);
      _poolTiles = <_LetterTile>[...used, ...unused];
    });
  }

  void _pickPoolTile(_LetterTile tile) {
    if (_roundSolved || _usedTileIds.contains(tile.id)) return;
    final emptyIdx = _answerSlots.indexWhere((slot) => slot == null);
    if (emptyIdx < 0) return;

    setState(() {
      _answerSlots[emptyIdx] = tile;
      _usedTileIds.add(tile.id);
      _showWrongFlash = false;
    });

    _evaluateIfComplete();
  }

  void _removeSlotTile(int slotIndex) {
    if (_roundSolved || _lockedSlotIndices.contains(slotIndex)) return;
    final tile = _answerSlots[slotIndex];
    if (tile == null) return;

    setState(() {
      _answerSlots[slotIndex] = null;
      _usedTileIds.remove(tile.id);
      _showWrongFlash = false;
    });
  }

  void _backspace() {
    if (_roundSolved) return;
    for (var i = _answerSlots.length - 1; i >= 0; i--) {
      if (_answerSlots[i] != null && !_lockedSlotIndices.contains(i)) {
        _removeSlotTile(i);
        return;
      }
    }
  }

  void _clearUnlocked() {
    if (_roundSolved) return;
    setState(() {
      for (var i = 0; i < _answerSlots.length; i++) {
        if (!_lockedSlotIndices.contains(i) && _answerSlots[i] != null) {
          _usedTileIds.remove(_answerSlots[i]!.id);
          _answerSlots[i] = null;
        }
      }
      _showWrongFlash = false;
    });
  }

  void _useLetterHint() {
    if (_roundSolved) return;
    final target = _targetWord;

    // Pick the first slot that is either empty or holds the wrong letter.
    int slotIdx = -1;
    for (var i = 0; i < target.length; i++) {
      if (_lockedSlotIndices.contains(i)) continue;
      if (_answerSlots[i]?.char != target[i]) {
        slotIdx = i;
        break;
      }
    }
    if (slotIdx < 0) return;

    final neededChar = target[slotIdx];

    setState(() {
      // Free whatever is currently in slotIdx.
      final existing = _answerSlots[slotIdx];
      if (existing != null) {
        _usedTileIds.remove(existing.id);
        _answerSlots[slotIdx] = null;
      }

      // Find an available matching tile (either unused or in an unlocked slot).
      _LetterTile? found;
      for (final tile in _poolTiles) {
        if (tile.char == neededChar && !_usedTileIds.contains(tile.id)) {
          found = tile;
          break;
        }
      }
      if (found == null) {
        for (var i = 0; i < _answerSlots.length; i++) {
          if (_lockedSlotIndices.contains(i)) continue;
          final slotTile = _answerSlots[i];
          if (slotTile != null && slotTile.char == neededChar) {
            found = slotTile;
            _answerSlots[i] = null;
            break;
          }
        }
      }

      if (found != null) {
        _answerSlots[slotIdx] = found;
        _usedTileIds.add(found.id);
        _lockedSlotIndices.add(slotIdx);
        _hintsUsedThisWord++;
        _showWrongFlash = false;
      }
    });

    _evaluateIfComplete();
  }

  void _revealAnswer() {
    if (_roundSolved) return;
    final target = _targetWord;
    final solvedSlots = List<_LetterTile?>.generate(
      target.length,
      (i) => _LetterTile(id: i, char: target[i]),
    );

    setState(() {
      _answerSlots = solvedSlots;
      _usedTileIds = _poolTiles.map((t) => t.id).toSet();
      _lockedSlotIndices =
          List<int>.generate(target.length, (i) => i).toSet();
      _roundSolved = true;
      _revealed = true;
      _showWrongFlash = false;
      _currentStreak = 0;
      if (!_missedPairs.any((p) => p.id == _currentPair.id)) {
        _missedPairs.add(_currentPair);
      }
    });
  }

  void _evaluateIfComplete() {
    if (_answerSlots.any((s) => s == null)) return;
    final attempt = _answerSlots.map((t) => t!.char).join();

    if (attempt == _targetWord) {
      widget.controller.recordWordStudied(
        _currentPair.id,
        source: StudySource.scramble,
      );
      setState(() {
        _roundSolved = true;
        _revealed = false;
        _showWrongFlash = false;
        _score++;
        _currentStreak++;
        if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
      });
    } else {
      setState(() => _showWrongFlash = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Not quite right — tap any letter to rearrange!'),
            duration: Duration(milliseconds: 1400),
          ),
        );
    }
  }

  void _nextWord() {
    if (_currentIndex + 1 < _roundPairs.length) {
      _loadWordAt(_currentIndex + 1);
      return;
    }

    widget.controller.recordStudyActivity(count: _score.clamp(1, 8));
    setState(() => _completed = true);
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final hasWords = _roundPairs.isNotEmpty;
    final progress = hasWords
        ? (_completed
            ? 1.0
            : (_currentIndex + (_roundSolved ? 1 : 0)) / _roundPairs.length)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Scramble'),
        actions: [
          IconButton(
            tooltip: 'New game',
            onPressed: () => _startNewGame(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 780,
          child: _completed
              ? _ScrambleSummaryView(
                  total: _roundPairs.length,
                  score: _score,
                  bestStreak: _bestStreak,
                  missedPairs: _missedPairs,
                  controller: widget.controller,
                  onRetryMissed: () => _startNewGame(customPairs: _missedPairs),
                  onPlayAgain: () => _startNewGame(),
                  onDone: () => Navigator.of(context).pop(),
                )
              : Column(
                  children: [
                    // Progress header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                      ),
                      child: Row(
                        children: [
                          Text(
                            hasWords
                                ? 'Scramble ${_currentIndex + 1} of ${_roundPairs.length}'
                                : 'No words',
                            style: context.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (_currentStreak >= 2) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: oppor.oppositeContainer,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 13,
                                    color: oppor.oppositeAccent,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${_currentStreak}x',
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                      color: oppor.oppositeAccent,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: oppor.successContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Text(
                              'Solved: $_score',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceLg,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: oppor.wordContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            oppor.wordAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceXs),

                    // Category & Level filters
                    CategoryChipBar(
                      selectedCategory: _selectedCategory,
                      onSelected: (cat) {
                        _selectedCategory = cat;
                        _startNewGame();
                      },
                    ),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spaceLg,
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: const Text('All Levels'),
                              visualDensity: VisualDensity.compact,
                              selected: _selectedDifficulty == null,
                              onSelected: (_) {
                                _selectedDifficulty = null;
                                _startNewGame();
                              },
                            ),
                          ),
                          for (final level in DifficultyLevel.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(level.label),
                                visualDensity: VisualDensity.compact,
                                selected: _selectedDifficulty == level,
                                onSelected: (selected) {
                                  _selectedDifficulty =
                                      selected ? level : null;
                                  _startNewGame();
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Main game board
                    Expanded(
                      child: hasWords
                          ? _buildBoard(oppor)
                          : const Center(child: Text('No words available.')),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildBoard(OpporColors oppor) {
    final pair = _currentPair;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSaved = widget.controller.isSaved(pair.id);

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // Clue card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spaceLg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: oppor.wordContainer,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusPill,
                            ),
                          ),
                          child: Text(
                            'UNSCRAMBLE THE OPPOSITE OF',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                        const Spacer(),
                        DifficultyBadge(level: pair.difficulty, compact: true),
                        IconButton(
                          tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              widget.controller.toggleSaved(pair.id),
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
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      pair.word,
                      style: context.textTheme.displaySmall?.copyWith(
                        color: oppor.wordAccent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pair.wordPhonetic}  •  ${pair.partOfSpeech.abbreviation}  •  ${pair.category.label}',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pair.wordDefinition,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                    if (_showMeaningHint && !_roundSolved) ...[
                      const SizedBox(height: AppConstants.spaceSm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppConstants.spaceSm),
                        decoration: BoxDecoration(
                          color: oppor.warningContainer.withValues(alpha: 0.55),
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusSm),
                        ),
                        child: Text(
                          'Target meaning: ${pair.oppositeDefinition}',
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),

            // Answer slots tray
            Text(
              'YOUR ANSWER (${_answerSlots.length} LETTERS)',
              textAlign: TextAlign.center,
              style: context.textTheme.labelSmall?.copyWith(
                color: _showWrongFlash
                    ? oppor.danger
                    : _roundSolved
                        ? oppor.success
                        : context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _answerSlots.length; i++)
                  _AnswerSlotTile(
                    tile: _answerSlots[i],
                    isLocked: _lockedSlotIndices.contains(i),
                    isSolved: _roundSolved && !_revealed,
                    isRevealed: _revealed,
                    isWrong: _showWrongFlash,
                    onTap: () => _removeSlotTile(i),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),

            // Scrambled letter pool (hidden once solved)
            if (!_roundSolved) ...[
              Text(
                'TAP LETTERS TO BUILD THE OPPOSITE',
                textAlign: TextAlign.center,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tile in _poolTiles)
                    _ScramblePoolTile(
                      char: tile.char,
                      isUsed: _usedTileIds.contains(tile.id),
                      onTap: () => _pickPoolTile(tile),
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceLg),

              // Action toolbar
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _backspace,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.backspace_outlined, size: 17),
                    label: const Text('Undo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _clearUnlocked,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.clear_all_rounded, size: 18),
                    label: const Text('Clear'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _reshuffleRemainingPool,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.shuffle_rounded, size: 18),
                    label: const Text('Shuffle'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: _useLetterHint,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      backgroundColor: oppor.warningContainer,
                      foregroundColor: oppor.warning,
                    ),
                    icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
                    label: Text(
                      _hintsUsedThisWord > 0
                          ? 'Hint ($_hintsUsedThisWord)'
                          : 'Hint',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceXs),
              Center(
                child: Wrap(
                  spacing: 12,
                  children: [
                    TextButton(
                      onPressed: () =>
                          setState(() => _showMeaningHint = !_showMeaningHint),
                      child: Text(
                        _showMeaningHint ? 'Hide meaning' : 'Show meaning clue',
                      ),
                    ),
                    TextButton(
                      onPressed: _revealAnswer,
                      child: const Text('Reveal word'),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Solved / Revealed feedback card
              Container(
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                decoration: BoxDecoration(
                  color: _revealed
                      ? oppor.warningContainer.withValues(alpha: 0.72)
                      : oppor.successContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  border: Border.all(
                    color: (_revealed ? oppor.warning : oppor.success)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _revealed
                              ? Icons.visibility_rounded
                              : Icons.check_circle_rounded,
                          color: _revealed ? oppor.warning : oppor.success,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _revealed
                                ? 'Answer: ${pair.opposite}'
                                : _currentStreak >= 2
                                    ? 'Unscrambled! ${_currentStreak} in a row!'
                                    : 'Unscrambled correctly!',
                            style: context.textTheme.titleSmall?.copyWith(
                              color: _revealed ? oppor.warning : oppor.success,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${pair.opposite} ${pair.oppositePhonetic}: ${pair.oppositeDefinition}',
                      style: context.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '"${pair.oppositeExample}"',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _nextWord,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  icon: Icon(
                    _currentIndex + 1 == _roundPairs.length
                        ? Icons.flag_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    _currentIndex + 1 == _roundPairs.length
                        ? 'See Results'
                        : 'Next Word',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _AnswerSlotTile extends StatelessWidget {
  const _AnswerSlotTile({
    required this.tile,
    required this.isLocked,
    required this.isSolved,
    required this.isRevealed,
    required this.isWrong,
    required this.onTap,
  });

  final _LetterTile? tile;
  final bool isLocked;
  final bool isSolved;
  final bool isRevealed;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final hasLetter = tile != null;

    Color bg;
    Color border;
    Color fg;

    if (isSolved) {
      bg = oppor.success;
      border = oppor.success;
      fg = Colors.white;
    } else if (isRevealed) {
      bg = oppor.warningContainer;
      border = oppor.warning;
      fg = oppor.warning;
    } else if (isWrong) {
      bg = oppor.dangerContainer;
      border = oppor.danger;
      fg = oppor.danger;
    } else if (isLocked) {
      bg = oppor.warningContainer;
      border = oppor.warning;
      fg = oppor.warning;
    } else if (hasLetter) {
      bg = oppor.oppositeContainer;
      border = oppor.oppositeAccent;
      fg = oppor.oppositeAccent;
    } else {
      bg = Theme.of(context).cardTheme.color ?? context.colors.surface;
      border = oppor.cardBorder;
      fg = context.colors.onSurfaceVariant;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: (hasLetter && !isLocked && !isSolved && !isRevealed) ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppConstants.fastDuration,
          width: 44,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: border,
              width: (hasLetter || isWrong) ? 1.8 : 1.2,
            ),
          ),
          child: Center(
            child: Text(
              tile?.char ?? '',
              style: context.textTheme.titleLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScramblePoolTile extends StatelessWidget {
  const _ScramblePoolTile({
    required this.char,
    required this.isUsed,
    required this.onTap,
  });

  final String char;
  final bool isUsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return AnimatedOpacity(
      duration: AppConstants.fastDuration,
      opacity: isUsed ? 0.22 : 1.0,
      child: Material(
        color: isUsed
            ? context.colors.surfaceContainerHighest
            : oppor.wordContainer,
        borderRadius: BorderRadius.circular(12),
        elevation: isUsed ? 0 : 1,
        shadowColor: oppor.wordAccent.withValues(alpha: 0.2),
        child: InkWell(
          onTap: isUsed ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 46,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isUsed
                    ? oppor.cardBorder
                    : oppor.wordAccent.withValues(alpha: 0.45),
                width: 1.4,
              ),
            ),
            child: Center(
              child: Text(
                char,
                style: context.textTheme.titleLarge?.copyWith(
                  color: isUsed
                      ? context.colors.onSurfaceVariant
                      : oppor.onWordContainer,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrambleSummaryView extends StatelessWidget {
  const _ScrambleSummaryView({
    required this.total,
    required this.score,
    required this.bestStreak,
    required this.missedPairs,
    required this.controller,
    required this.onRetryMissed,
    required this.onPlayAgain,
    required this.onDone,
  });

  final int total;
  final int score;
  final int bestStreak;
  final List<OppositePair> missedPairs;
  final OpporController controller;
  final VoidCallback onRetryMissed;
  final VoidCallback onPlayAgain;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final ratio = total == 0 ? 0.0 : score / total;
    final pct = (ratio * 100).round();

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spaceLg),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceXl),
            child: Column(
              children: [
                ProgressRing(
                  progress: ratio,
                  size: 116,
                  strokeWidth: 10,
                  activeColor: pct >= 70 ? oppor.success : oppor.warning,
                  trackColor: pct >= 70
                      ? oppor.successContainer
                      : oppor.warningContainer,
                  child: Text(
                    '$pct%',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: pct >= 70 ? oppor.success : oppor.warning,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  pct == 100 ? 'Word Master!' : 'Scramble Complete!',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You unscrambled $score of $total opposite words.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.successContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$score',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Solved',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.warningContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${missedPairs.length}',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.warning,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Revealed',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: oppor.oppositeContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${bestStreak}x',
                              style: context.textTheme.titleMedium?.copyWith(
                                color: oppor.oppositeAccent,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              'Best Streak',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: oppor.oppositeAccent,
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
                if (missedPairs.isNotEmpty) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onRetryMissed,
                      style: FilledButton.styleFrom(
                        backgroundColor: oppor.warning,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: Text(
                        'Retry ${missedPairs.length} Revealed ${missedPairs.length == 1 ? 'Word' : 'Words'}',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXs),
                ],
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onPlayAgain,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Play Again'),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceXs),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onDone,
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

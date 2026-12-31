import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/speech_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_highlight.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/entities/study_history_entry.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/category_visuals.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/opposite_pair_card.dart';
import 'admin_dashboard_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';
import 'word_detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

enum _HistoryFilter { all, words, quizzes }

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _favSearchController = TextEditingController();
  String _favQuery = '';
  WordCategory? _favCategory;
  _HistoryFilter _historyFilter = _HistoryFilter.all;

  @override
  void dispose() {
    _favSearchController.dispose();
    super.dispose();
  }

  void _openSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SettingsSheet(controller: widget.controller),
    );
  }

  void _removeFavouriteWithUndo(OppositePair pair) {
    widget.controller.toggleSaved(pair.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Removed "${pair.word} ↔ ${pair.opposite}" from favourites',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!widget.controller.isSaved(pair.id)) {
                widget.controller.toggleSaved(pair.id);
              }
            },
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _confirmClearAllSaved() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all favourites?'),
        content: Text(
          'Remove all ${widget.controller.savedIds.length} saved opposite word pairs from your favourites list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.opporColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.controller.clearAllSaved();
      if (mounted) {
        setState(() {
          _favQuery = '';
          _favCategory = null;
          _favSearchController.clear();
        });
      }
    }
  }

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear learning history?'),
        content: const Text(
          'This removes your studied words timeline and completed quiz log. Saved favourites and mastered counts will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.opporColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear History'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.controller.clearLearningHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final savedPairs = controller.savedPairs;
    final filteredSaved = savedPairs.where((pair) {
      if (_favCategory != null && pair.category != _favCategory) return false;
      return pair.matchesQuery(_favQuery);
    }).toList();
    final masteredPairs = controller.masteredPairs;
    final quizHistory = controller.quizHistory;
    final studyHistory = controller.studyHistory;
    final totalHistoryCount = quizHistory.length + studyHistory.length;
    final oppor = context.opporColors;

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: ResponsiveContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceMd,
                  AppConstants.spaceMd,
                  AppConstants.spaceXs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Library',
                            style: context.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Revisit favourite pairs, mastered words & quiz history',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Settings',
                      onPressed: () => _openSettingsSheet(context),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceLg,
                ),
                child: TabBar(
                  dividerColor: oppor.cardBorder,
                  indicatorColor: oppor.wordAccent,
                  labelColor: oppor.wordAccent,
                  unselectedLabelColor: context.colors.onSurfaceVariant,
                  tabs: [
                    Tab(text: 'Saved (${savedPairs.length})'),
                    Tab(text: 'Mastered (${masteredPairs.length})'),
                    Tab(text: 'History ($totalHistoryCount)'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Saved / Favourites tab
                    savedPairs.isEmpty
                        ? EmptyStateView(
                            icon: Icons.bookmark_outline_rounded,
                            title: 'No favourite pairs yet',
                            message:
                                'Tap the bookmark icon on any opposite word pair to save and revisit it here anytime.',
                            actionLabel: 'Explore Words',
                            onAction: () => controller.setTab(1),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(
                              AppConstants.spaceLg,
                              AppConstants.spaceMd,
                              AppConstants.spaceLg,
                              AppConstants.space2xl,
                            ),
                            children: [
                              // Action bar to study or quiz favourites
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => controller.openFlashcards(
                                        filter: FlashcardDeckFilter.saved,
                                      ),
                                      icon: const Icon(
                                        Icons.style_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Study Saved'),
                                    ),
                                  ),
                                  const SizedBox(width: AppConstants.spaceXs),
                                  Expanded(
                                    child: FilledButton.tonalIcon(
                                      onPressed: () =>
                                          controller.openQuizPreset(
                                        savedOnly: true,
                                      ),
                                      icon: const Icon(
                                        Icons.quiz_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Quiz Saved'),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton.outlined(
                                    tooltip: 'Clear all favourites',
                                    onPressed: _confirmClearAllSaved,
                                    icon: const Icon(
                                      Icons.delete_sweep_outlined,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppConstants.spaceMd),

                              // Search within favourites (shown when 2+ saved)
                              if (savedPairs.length >= 2) ...[
                                TextField(
                                  controller: _favSearchController,
                                  onChanged: (val) =>
                                      setState(() => _favQuery = val),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Search your ${savedPairs.length} favourites...',
                                    prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 20,
                                    ),
                                    suffixIcon: _favQuery.isNotEmpty
                                        ? IconButton(
                                            tooltip: 'Clear search',
                                            onPressed: () {
                                              _favSearchController.clear();
                                              setState(() => _favQuery = '');
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceXs),
                                CategoryChipBar(
                                  selectedCategory: _favCategory,
                                  padding: EdgeInsets.zero,
                                  onSelected: (cat) =>
                                      setState(() => _favCategory = cat),
                                ),
                                const SizedBox(height: AppConstants.spaceSm),
                              ],

                              if (filteredSaved.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppConstants.spaceXl,
                                  ),
                                  child: EmptyStateView(
                                    icon: Icons.search_off_rounded,
                                    title: 'No matching favourites',
                                    message:
                                        'Try clearing the search text or category filter.',
                                    actionLabel: 'Show All Saved',
                                    onAction: () {
                                      _favSearchController.clear();
                                      setState(() {
                                        _favQuery = '';
                                        _favCategory = null;
                                      });
                                    },
                                  ),
                                )
                              else
                                for (final pair in filteredSaved) ...[
                                  OppositePairCard(
                                    pair: pair,
                                    isSaved: true,
                                    isMastered: controller.isMastered(pair.id),
                                    onSpeak: () => controller.speakPair(pair),
                                    onToggleSaved: () =>
                                        _removeFavouriteWithUndo(pair),
                                    onTap: () => showWordDetailScreen(
                                      context: context,
                                      controller: controller,
                                      pair: pair,
                                      sequence: filteredSaved,
                                    ),
                                  ),
                                  const SizedBox(height: AppConstants.spaceSm),
                                ],
                            ],
                          ),

                    // Mastered tab
                    masteredPairs.isEmpty
                        ? EmptyStateView(
                            icon: Icons.verified_outlined,
                            title: 'Start building mastery',
                            message:
                                'Mark pairs as mastered inside Flashcards or Word Detail to track your progress.',
                            actionLabel: 'Open Flashcards',
                            onAction: () => controller.openFlashcards(),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            itemCount: masteredPairs.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spaceSm),
                            itemBuilder: (context, index) {
                              final pair = masteredPairs[index];
                              return OppositePairCard(
                                pair: pair,
                                isSaved: controller.isSaved(pair.id),
                                isMastered: true,
                                onToggleSaved: () =>
                                    controller.toggleSaved(pair.id),
                                onTap: () => showWordDetailScreen(
                                  context: context,
                                  controller: controller,
                                  pair: pair,
                                  sequence: masteredPairs,
                                ),
                              );
                            },
                          ),

                    // Learning History tab (Studied Words + Completed Quizzes)
                    _buildLearningHistoryTab(
                      context: context,
                      controller: controller,
                      studyHistory: studyHistory,
                      quizHistory: quizHistory,
                      oppor: oppor,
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

  Widget _buildLearningHistoryTab({
    required BuildContext context,
    required OpporController controller,
    required List<StudyHistoryEntry> studyHistory,
    required List<QuizResult> quizHistory,
    required OpporColors oppor,
  }) {
    if (studyHistory.isEmpty && quizHistory.isEmpty) {
      return EmptyStateView(
        icon: Icons.history_rounded,
        title: 'No learning history yet',
        message:
            'Study opposite pairs, play practice games, or complete a quiz to see your activity timeline here.',
        actionLabel: 'Explore Words',
        onAction: () => controller.setTab(1),
      );
    }

    // Build chronological merged timeline entries for "All" filter.
    final showWords = _historyFilter == _HistoryFilter.all ||
        _historyFilter == _HistoryFilter.words;
    final showQuizzes = _historyFilter == _HistoryFilter.all ||
        _historyFilter == _HistoryFilter.quizzes;

    final timeline = <({DateTime timestamp, Widget widget})>[];

    if (showWords) {
      for (final entry in studyHistory) {
        final pair = controller.findById(entry.pairId);
        if (pair == null) continue;
        final isSaved = controller.isSaved(pair.id);
        final sourceIcon = switch (entry.lastSource) {
          StudySource.detail => Icons.menu_book_rounded,
          StudySource.flashcards => Icons.style_rounded,
          StudySource.quiz => Icons.quiz_rounded,
          StudySource.matchGame => Icons.extension_rounded,
          StudySource.fillBlanks => Icons.edit_note_rounded,
          StudySource.scramble => Icons.spellcheck_rounded,
        };

        timeline.add((
          timestamp: entry.lastStudiedAt,
          widget: Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceMd,
                vertical: AppConstants.spaceXxs,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: oppor.wordContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(sourceIcon, color: oppor.wordAccent, size: 20),
              ),
              title: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 5,
                children: [
                  Text(
                    pair.word,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: oppor.wordAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(Icons.compare_arrows_rounded, size: 14),
                  Text(
                    pair.opposite,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: oppor.oppositeAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (entry.timesStudied > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: oppor.successContainer,
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Text(
                        '${entry.timesStudied}x',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: oppor.success,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                '${entry.lastSource.label}  •  ${pair.category.label}  •  ${formatShortDate(entry.lastStudiedAt)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Save favourite',
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.toggleSaved(pair.id),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isSaved
                      ? oppor.wordAccent
                      : context.colors.onSurfaceVariant,
                ),
              ),
              onTap: () => showWordDetailScreen(
                context: context,
                controller: controller,
                pair: pair,
              ),
            ),
          ),
        ));
      }
    }

    if (showQuizzes) {
      for (final item in quizHistory) {
        final strong = item.percentage >= 75;
        final mid = item.percentage >= 50 && item.percentage < 75;
        final fg = strong
            ? oppor.success
            : mid
                ? oppor.warning
                : oppor.oppositeAccent;
        final bg = strong
            ? oppor.successContainer
            : mid
                ? oppor.warningContainer
                : oppor.oppositeContainer;

        timeline.add((
          timestamp: item.completedAt,
          widget: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceMd,
                vertical: AppConstants.spaceXs,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(item.mode.icon, color: fg),
              ),
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      item.mode.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (item.isTimed) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: oppor.wordContainer,
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 11,
                            color: oppor.wordAccent,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${item.scorePoints} pts',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Text(
                '${item.categoryFilter ?? 'All categories'}  •  ${formatShortDate(item.completedAt)}',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  '${item.correctCount}/${item.totalCount}  ${item.percentage}%',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ));
      }
    }

    timeline.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spaceLg,
        AppConstants.spaceMd,
        AppConstants.spaceLg,
        AppConstants.space2xl,
      ),
      children: [
        // Filter header + clear action
        Row(
          children: [
            Expanded(
              child: Text(
                'Learning Timeline',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _confirmClearHistory,
              style: TextButton.styleFrom(
                foregroundColor: oppor.danger,
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spaceXs),
        SegmentedButton<_HistoryFilter>(
          segments: [
            ButtonSegment<_HistoryFilter>(
              value: _HistoryFilter.all,
              label: Text('All (${studyHistory.length + quizHistory.length})'),
            ),
            ButtonSegment<_HistoryFilter>(
              value: _HistoryFilter.words,
              label: Text('Words (${studyHistory.length})'),
            ),
            ButtonSegment<_HistoryFilter>(
              value: _HistoryFilter.quizzes,
              label: Text('Quizzes (${quizHistory.length})'),
            ),
          ],
          selected: <_HistoryFilter>{_historyFilter},
          onSelectionChanged: (set) =>
              setState(() => _historyFilter = set.first),
        ),
        const SizedBox(height: AppConstants.spaceMd),

        if (timeline.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spaceXl),
            child: EmptyStateView(
              icon: _historyFilter == _HistoryFilter.quizzes
                  ? Icons.quiz_outlined
                  : Icons.menu_book_outlined,
              title: _historyFilter == _HistoryFilter.quizzes
                  ? 'No quizzes completed yet'
                  : 'No words studied yet',
              message: _historyFilter == _HistoryFilter.quizzes
                  ? 'Finish any quiz to record your score and accuracy here.'
                  : 'Open any opposite word pair or flip flashcards to start logging studied words.',
            ),
          )
        else
          for (final entry in timeline) ...[
            entry.widget,
            const SizedBox(height: AppConstants.spaceSm),
          ],
      ],
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.controller});

  final OpporController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final oppor = context.opporColors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spaceLg,
              0,
              AppConstants.spaceLg,
              AppConstants.spaceLg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferences',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (controller.currentUser != null) ...[
                  const SizedBox(height: AppConstants.spaceMd),
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: oppor.wordContainer.withValues(alpha: 0.65),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusMd),
                      border: Border.all(
                        color: oppor.wordAccent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: oppor.wordAccent,
                          foregroundColor: Colors.white,
                          child: Text(
                            controller.currentUser!.initials,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceSm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                controller.currentUser!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                controller.currentUser!.isGuest
                                    ? 'Guest session (offline)'
                                    : controller.currentUser!.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            controller.signOut();
                          },
                          child: Text(
                            controller.currentUser!.isGuest
                                ? 'Sign In'
                                : 'Sign Out',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  'Appearance',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined, size: 18),
                        label: Text('System'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined, size: 18),
                        label: Text('Light'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined, size: 18),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: <ThemeMode>{controller.themeMode},
                    onSelectionChanged: (set) =>
                        controller.setThemeMode(set.first),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Text(
                  'Pronunciation Accent (TTS)',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<SpeechAccent>(
                    segments: const [
                      ButtonSegment<SpeechAccent>(
                        value: SpeechAccent.us,
                        icon: Icon(Icons.record_voice_over_outlined, size: 17),
                        label: Text('US English'),
                      ),
                      ButtonSegment<SpeechAccent>(
                        value: SpeechAccent.uk,
                        icon: Icon(Icons.record_voice_over_outlined, size: 17),
                        label: Text('UK English'),
                      ),
                    ],
                    selected: <SpeechAccent>{controller.speechAccent},
                    onSelectionChanged: (set) =>
                        controller.setSpeechAccent(set.first),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),
                Row(
                  children: [
                    Text(
                      'Daily Study Goal',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${controller.dailyGoal} pairs / day',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: oppor.wordAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: controller.dailyGoal.toDouble(),
                  min: 3,
                  max: 25,
                  divisions: 22,
                  label: '${controller.dailyGoal}',
                  onChanged: (val) => controller.setDailyGoal(val.round()),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.person_outline_rounded,
                    color: oppor.wordAccent,
                  ),
                  title: const Text('Profile, Achievements & Themes'),
                  subtitle: const Text('Edit username, reminders & palettes'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    showProfileScreen(
                      context: context,
                      controller: controller,
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.leaderboard_rounded,
                    color: oppor.warning,
                  ),
                  title: const Text('Leaderboard'),
                  subtitle: const Text('See rankings and quiz scores'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    showLeaderboardScreen(
                      context: context,
                      controller: controller,
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.admin_panel_settings_outlined,
                    color: oppor.oppositeAccent,
                  ),
                  title: const Text('Admin Dashboard'),
                  subtitle: const Text('Manage words, questions & local DB'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    showAdminDashboardScreen(
                      context: context,
                      controller: controller,
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.waving_hand_outlined,
                    color: oppor.wordAccent,
                  ),
                  title: const Text('Replay Welcome Tour'),
                  subtitle: const Text('View the 3-step learning introduction'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    controller.replayOnboarding();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline_rounded, color: oppor.wordAccent),
                  title: const Text('${AppConstants.appName} v${AppConstants.appVersion}'),
                  subtitle: Text(
                    '${controller.allPairs.length} curated pairs • Offline-first storage',
                  ),
                ),
                const SizedBox(height: AppConstants.spaceXs),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmReset(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: oppor.danger,
                      side: BorderSide(color: oppor.danger.withValues(alpha: 0.45)),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Reset Learning Progress'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This will clear saved pairs, mastered words, quiz history, and your study streak on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.opporColors.danger,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.resetAllProgress();
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('All learning progress has been reset.')),
          );
      }
    }
  }
}

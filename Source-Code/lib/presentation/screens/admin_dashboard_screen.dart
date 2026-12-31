import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/custom_question.dart';
import '../../domain/entities/opposite_pair.dart';
import '../../domain/entities/word_enums.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/app_motion.dart';
import '../widgets/category_visuals.dart';
import '../widgets/difficulty_badge.dart';

Future<void> showAdminDashboardScreen({
  required BuildContext context,
  required OpporController controller,
}) {
  return Navigator.of(context).push<void>(
    OpporPageRoute<void>(
      builder: (_) => AdminDashboardScreen(controller: controller),
    ),
  );
}

/// Offline Admin Content Management Dashboard for managing opposite word pairs,
/// categories, custom quiz questions, daily spotlights, motivational quotes,
/// and local database backup snapshots.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final TextEditingController _wordSearchController = TextEditingController();
  final TextEditingController _quoteController = TextEditingController();
  String _wordFilter = '';

  @override
  void dispose() {
    _wordSearchController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  Future<void> _openWordEditor({OppositePair? existing}) async {
    final result = await showDialog<OppositePair>(
      context: context,
      builder: (_) => _WordPairEditorDialog(existing: existing),
    );
    if (result == null) return;
    await widget.controller.upsertWordPair(result);
    if (mounted) {
      showInteractiveFeedback(
        context,
        message: existing == null
            ? 'Added "${result.word} ↔ ${result.opposite}" to local DB'
            : 'Updated "${result.word} ↔ ${result.opposite}"',
        isSuccess: true,
      );
    }
  }

  Future<void> _openQuestionEditor({CustomQuestion? existing}) async {
    final result = await showDialog<CustomQuestion>(
      context: context,
      builder: (_) => _QuestionEditorDialog(existing: existing),
    );
    if (result == null) return;
    await widget.controller.upsertCustomQuestion(result);
    if (mounted) {
      showInteractiveFeedback(
        context,
        message: existing == null
            ? 'Added custom quiz question'
            : 'Updated custom quiz question',
        isSuccess: true,
      );
    }
  }

  Future<void> _exportBackup() async {
    final jsonText = await widget.controller.exportDatabaseJson();
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (mounted) {
      showInteractiveFeedback(
        context,
        message: 'Copied local database JSON backup to clipboard!',
        isSuccess: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final oppor = context.opporColors;
        final brightness = Theme.of(context).brightness;
        final allPairs = controller.allPairs;
        final filteredWords = allPairs.where((p) {
          if (_wordFilter.trim().isEmpty) return true;
          return p.matchesQuery(_wordFilter);
        }).toList();

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Admin Dashboard'),
              actions: [
                IconButton(
                  tooltip: 'Export local DB JSON backup',
                  onPressed: _exportBackup,
                  icon: const Icon(Icons.download_rounded),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: oppor.wordAccent,
                labelColor: oppor.wordAccent,
                tabs: [
                  Tab(text: 'Words (${allPairs.length})'),
                  Tab(text: 'Categories (${WordCategory.values.length})'),
                  Tab(text: 'Questions (${controller.customQuestions.length})'),
                  const Tab(text: 'Content & DB'),
                ],
              ),
            ),
            body: SafeArea(
              child: ResponsiveContent(
                maxWidth: 920,
                child: TabBarView(
                  children: [
                    // ── Tab 1: Opposite Words Manager ────────────────────
                    Column(
                      children: [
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
                                child: TextField(
                                  controller: _wordSearchController,
                                  onChanged: (val) =>
                                      setState(() => _wordFilter = val),
                                  decoration: const InputDecoration(
                                    hintText: 'Filter opposite word pairs...',
                                    prefixIcon: Icon(Icons.search_rounded),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              FilledButton.icon(
                                onPressed: () => _openWordEditor(),
                                icon: const Icon(Icons.add_rounded, size: 19),
                                label: const Text('Add Pair'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(AppConstants.spaceLg),
                            itemCount: filteredWords.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppConstants.spaceXs),
                            itemBuilder: (context, index) {
                              final pair = filteredWords[index];
                              final isPinned =
                                  controller.pinnedDailyPairId == pair.id;
                              return Card(
                                child: ListTile(
                                  title: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        pair.word,
                                        style: TextStyle(
                                          color: oppor.wordAccent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.compare_arrows_rounded,
                                        size: 15,
                                      ),
                                      Text(
                                        pair.opposite,
                                        style: TextStyle(
                                          color: oppor.oppositeAccent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      if (isPinned)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: oppor.warningContainer,
                                            borderRadius: BorderRadius.circular(
                                              AppConstants.radiusPill,
                                            ),
                                          ),
                                          child: Text(
                                            'DAILY PIN',
                                            style: context.textTheme.labelSmall
                                                ?.copyWith(
                                              color: oppor.warning,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  subtitle: Row(
                                    children: [
                                      DifficultyBadge(
                                        level: pair.difficulty,
                                        compact: true,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          pair.category.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: isPinned
                                            ? 'Unpin daily word'
                                            : 'Pin as Daily Word',
                                        onPressed: () {
                                          controller.pinDailyPair(
                                            isPinned ? null : pair.id,
                                          );
                                          showInteractiveFeedback(
                                            context,
                                            message: isPinned
                                                ? 'Daily Word reset to auto rotation'
                                                : 'Pinned "${pair.word} ↔ ${pair.opposite}" as Daily Word',
                                          );
                                        },
                                        icon: Icon(
                                          isPinned
                                              ? Icons.push_pin_rounded
                                              : Icons.push_pin_outlined,
                                          color: isPinned
                                              ? oppor.warning
                                              : null,
                                          size: 19,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit word pair',
                                        onPressed: () =>
                                            _openWordEditor(existing: pair),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 19,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete word pair',
                                        onPressed: allPairs.length <= 1
                                            ? null
                                            : () {
                                                controller
                                                    .deleteWordPair(pair.id);
                                                showInteractiveFeedback(
                                                  context,
                                                  message:
                                                      'Deleted "${pair.word} ↔ ${pair.opposite}"',
                                                  isWarning: true,
                                                );
                                              },
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 19,
                                          color: oppor.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    // ── Tab 2: Categories Overview ───────────────────────
                    ListView.separated(
                      padding: const EdgeInsets.all(AppConstants.spaceLg),
                      itemCount: WordCategory.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceSm),
                      itemBuilder: (context, index) {
                        final cat = WordCategory.values[index];
                        final total = controller.countByCategory(cat);
                        final mastered =
                            controller.masteredCountByCategory(cat);
                        final color = cat.accentColor(brightness);
                        return Card(
                          child: ListTile(
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(cat.icon, color: color),
                            ),
                            title: Text(
                              cat.label,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            subtitle: Text(
                              '${cat.description}\n$total pairs • $mastered mastered',
                            ),
                            isThreeLine: true,
                            trailing: OutlinedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                controller.openExploreWithCategory(cat);
                              },
                              child: const Text('Inspect'),
                            ),
                          ),
                        );
                      },
                    ),

                    // ── Tab 3: Custom Quiz Questions Manager ─────────────
                    Column(
                      children: [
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
                                child: Text(
                                  'Custom MCQ Questions',
                                  style: context.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              FilledButton.icon(
                                onPressed: () => _openQuestionEditor(),
                                icon: const Icon(Icons.add_rounded, size: 19),
                                label: const Text('Add Question'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: controller.customQuestions.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppConstants.spaceXl,
                                    ),
                                    child: Text(
                                      'No custom questions yet.\nTap "Add Question" to create custom MCQs included in quizzes.',
                                      textAlign: TextAlign.center,
                                      style: context.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: context.colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(
                                    AppConstants.spaceLg,
                                  ),
                                  itemCount: controller.customQuestions.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, index) {
                                    final q = controller.customQuestions[index];
                                    return Card(
                                      child: ListTile(
                                        title: Text(
                                          q.prompt,
                                          style: context.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Answer: ${q.correctAnswer} • ${q.category.label} • ${q.difficulty.label}',
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Edit question',
                                              onPressed: () =>
                                                  _openQuestionEditor(
                                                existing: q,
                                              ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 19,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete question',
                                              onPressed: () => controller
                                                  .deleteCustomQuestion(q.id),
                                              icon: Icon(
                                                Icons.delete_outline_rounded,
                                                size: 19,
                                                color: oppor.danger,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),

                    // ── Tab 4: Learning Content & Local Database ─────────
                    ListView(
                      padding: const EdgeInsets.all(AppConstants.spaceLg),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Local Database Health',
                                  style: context.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceXs),
                                Text(
                                  'Schema Version: v${controller.dbSchemaVersion} (100% offline)\n'
                                  'Opposite Word Pairs: ${controller.allPairs.length} (${controller.customPairs.length} custom/edited)\n'
                                  'Custom Quiz Questions: ${controller.customQuestions.length}\n'
                                  'Saved Favourites: ${controller.savedIds.length}\n'
                                  'Studied History Entries: ${controller.studyHistory.length}\n'
                                  'Completed Quizzes: ${controller.quizHistory.length}',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    height: 1.6,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceMd),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: _exportBackup,
                                      icon: const Icon(
                                        Icons.copy_all_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Copy JSON Backup'),
                                    ),
                                    OutlinedButton.icon(
                                      onPressed: () async {
                                        await controller.restoreDefaultPairs();
                                        if (context.mounted) {
                                          showInteractiveFeedback(
                                            context,
                                            message:
                                                'Restored default 72 opposite word pairs',
                                            isSuccess: true,
                                          );
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.restore_rounded,
                                        size: 18,
                                      ),
                                      label:
                                          const Text('Restore Default Words'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppConstants.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Motivational Notification Quotes',
                                  style: context.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceXs),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _quoteController,
                                        decoration: const InputDecoration(
                                          hintText:
                                              'Add an encouraging daily quote...',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton(
                                      onPressed: () async {
                                        final text =
                                            _quoteController.text.trim();
                                        if (text.length < 5) return;
                                        await controller
                                            .addMotivationQuote(text);
                                        _quoteController.clear();
                                        if (context.mounted) {
                                          showInteractiveFeedback(
                                            context,
                                            message:
                                                'Added motivational quote!',
                                            isSuccess: true,
                                          );
                                        }
                                      },
                                      child: const Text('Add'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppConstants.spaceSm),
                                if (controller.customQuotes.isEmpty)
                                  Text(
                                    'Using built-in rotating quotes. Active today: "${controller.todayMotivationQuote}"',
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  )
                                else
                                  for (final q in controller.customQuotes)
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(
                                        Icons.format_quote_rounded,
                                        color: oppor.wordAccent,
                                      ),
                                      title: Text(q),
                                      trailing: IconButton(
                                        onPressed: () =>
                                            controller.removeMotivationQuote(q),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: oppor.danger,
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WordPairEditorDialog extends StatefulWidget {
  const _WordPairEditorDialog({this.existing});

  final OppositePair? existing;

  @override
  State<_WordPairEditorDialog> createState() => _WordPairEditorDialogState();
}

class _WordPairEditorDialogState extends State<_WordPairEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wordCtrl;
  late final TextEditingController _oppCtrl;
  late final TextEditingController _wordIpaCtrl;
  late final TextEditingController _oppIpaCtrl;
  late final TextEditingController _wordDefCtrl;
  late final TextEditingController _oppDefCtrl;
  late final TextEditingController _wordExCtrl;
  late final TextEditingController _oppExCtrl;
  late final TextEditingController _tipCtrl;
  late WordCategory _category;
  late DifficultyLevel _difficulty;
  late PartOfSpeech _pos;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _wordCtrl = TextEditingController(text: e?.word ?? '');
    _oppCtrl = TextEditingController(text: e?.opposite ?? '');
    _wordIpaCtrl = TextEditingController(text: e?.wordPhonetic ?? '/.../');
    _oppIpaCtrl = TextEditingController(text: e?.oppositePhonetic ?? '/.../');
    _wordDefCtrl = TextEditingController(text: e?.wordDefinition ?? '');
    _oppDefCtrl = TextEditingController(text: e?.oppositeDefinition ?? '');
    _wordExCtrl = TextEditingController(text: e?.wordExample ?? '');
    _oppExCtrl = TextEditingController(text: e?.oppositeExample ?? '');
    _tipCtrl = TextEditingController(text: e?.usageTip ?? '');
    _category = e?.category ?? WordCategory.everyday;
    _difficulty = e?.difficulty ?? DifficultyLevel.beginner;
    _pos = e?.partOfSpeech ?? PartOfSpeech.adjective;
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    _oppCtrl.dispose();
    _wordIpaCtrl.dispose();
    _oppIpaCtrl.dispose();
    _wordDefCtrl.dispose();
    _oppDefCtrl.dispose();
    _wordExCtrl.dispose();
    _oppExCtrl.dispose();
    _tipCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final word = _wordCtrl.text.trim();
    final opp = _oppCtrl.text.trim();
    final pair = OppositePair(
      id: widget.existing?.id ??
          'custom_${DateTime.now().millisecondsSinceEpoch}',
      word: word,
      opposite: opp,
      wordPhonetic: _wordIpaCtrl.text.trim(),
      oppositePhonetic: _oppIpaCtrl.text.trim(),
      partOfSpeech: _pos,
      category: _category,
      difficulty: _difficulty,
      wordDefinition: _wordDefCtrl.text.trim(),
      oppositeDefinition: _oppDefCtrl.text.trim(),
      wordExample: _wordExCtrl.text.trim().isEmpty
          ? 'Here is a simple example using $word.'
          : _wordExCtrl.text.trim(),
      oppositeExample: _oppExCtrl.text.trim().isEmpty
          ? 'Here is a simple example using $opp.'
          : _oppExCtrl.text.trim(),
      usageTip: _tipCtrl.text.trim().isEmpty
          ? 'Compare "$word" and "$opp" inside context sentences.'
          : _tipCtrl.text.trim(),
      wordSynonyms: widget.existing?.wordSynonyms ?? const <String>[],
      oppositeSynonyms: widget.existing?.oppositeSynonyms ?? const <String>[],
    );
    Navigator.of(context).pop(pair);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add Opposite Pair' : 'Edit Opposite Pair',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _wordCtrl,
                        decoration: const InputDecoration(labelText: 'Word'),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _oppCtrl,
                        decoration: const InputDecoration(labelText: 'Opposite'),
                        validator: (v) =>
                            (v ?? '').trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _wordIpaCtrl,
                        decoration: const InputDecoration(labelText: 'Word IPA'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _oppIpaCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Opposite IPA'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<WordCategory>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: [
                          for (final c in WordCategory.values)
                            DropdownMenuItem(value: c, child: Text(c.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<DifficultyLevel>(
                        initialValue: _difficulty,
                        decoration: const InputDecoration(labelText: 'Level'),
                        items: [
                          for (final d in DifficultyLevel.values)
                            DropdownMenuItem(value: d, child: Text(d.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _difficulty = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PartOfSpeech>(
                  initialValue: _pos,
                  decoration:
                      const InputDecoration(labelText: 'Part of Speech'),
                  items: [
                    for (final p in PartOfSpeech.values)
                      DropdownMenuItem(value: p, child: Text(p.id)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _pos = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _wordDefCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Word meaning'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _oppDefCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Opposite meaning'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _wordExCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Word example sentence'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _oppExCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Opposite example sentence',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _tipCtrl,
                  decoration: const InputDecoration(labelText: 'Usage tip'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save Pair')),
      ],
    );
  }
}

class _QuestionEditorDialog extends StatefulWidget {
  const _QuestionEditorDialog({this.existing});

  final CustomQuestion? existing;

  @override
  State<_QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<_QuestionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _promptCtrl;
  late final List<TextEditingController> _optCtrls;
  late final TextEditingController _expCtrl;
  late int _correctIdx;
  late WordCategory _category;
  late DifficultyLevel _difficulty;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _promptCtrl = TextEditingController(text: e?.prompt ?? '');
    _optCtrls = List<TextEditingController>.generate(
      4,
      (i) => TextEditingController(
        text: (e != null && i < e.options.length) ? e.options[i] : '',
      ),
    );
    _expCtrl = TextEditingController(text: e?.explanation ?? '');
    _correctIdx = e?.correctIndex ?? 0;
    _category = e?.category ?? WordCategory.everyday;
    _difficulty = e?.difficulty ?? DifficultyLevel.beginner;
  }

  @override
  void dispose() {
    _promptCtrl.dispose();
    for (final c in _optCtrls) {
      c.dispose();
    }
    _expCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final question = CustomQuestion(
      id: widget.existing?.id ??
          'q_${DateTime.now().millisecondsSinceEpoch}',
      prompt: _promptCtrl.text.trim(),
      options: _optCtrls.map((c) => c.text.trim()).toList(),
      correctIndex: _correctIdx,
      explanation: _expCtrl.text.trim().isEmpty
          ? 'Correct answer: ${_optCtrls[_correctIdx].text.trim()}.'
          : _expCtrl.text.trim(),
      category: _category,
      difficulty: _difficulty,
    );
    Navigator.of(context).pop(question);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add Quiz Question' : 'Edit Quiz Question',
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _promptCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Question prompt',
                    hintText: 'Choose the opposite of "Brave"',
                  ),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < 4; i++) ...[
                  TextFormField(
                    controller: _optCtrls[i],
                    decoration: InputDecoration(
                      labelText: 'Option ${String.fromCharCode(65 + i)}',
                    ),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 8),
                ],
                DropdownButtonFormField<int>(
                  initialValue: _correctIdx,
                  decoration:
                      const InputDecoration(labelText: 'Correct option'),
                  items: [
                    for (var i = 0; i < 4; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text('Option ${String.fromCharCode(65 + i)}'),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _correctIdx = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<WordCategory>(
                        initialValue: _category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: [
                          for (final c in WordCategory.values)
                            DropdownMenuItem(value: c, child: Text(c.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<DifficultyLevel>(
                        initialValue: _difficulty,
                        decoration: const InputDecoration(labelText: 'Level'),
                        items: [
                          for (final d in DifficultyLevel.values)
                            DropdownMenuItem(value: d, child: Text(d.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _difficulty = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _expCtrl,
                  decoration: const InputDecoration(labelText: 'Explanation'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save Question')),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/word_enums.dart';
import '../../domain/usecases/smart_search_pairs.dart';
import '../controllers/oppor_controller.dart';
import '../widgets/adaptive_scaffold.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/opposite_pair_card.dart';
import 'word_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.controller});

  final OpporController controller;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;

  static const List<String> _smartSuggestions = <String>[
    'opposite of calm',
    'courageous',
    'ancient',
    'temperature',
    'abundant',
  ];

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.controller.searchQuery);
    widget.controller.addListener(_syncSearchController);
  }

  @override
  void didUpdateWidget(ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncSearchController);
      widget.controller.addListener(_syncSearchController);
      _syncSearchController();
    }
  }

  void _syncSearchController() {
    final query = widget.controller.searchQuery;
    if (_searchController.text != query) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncSearchController);
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String query, {bool saveHistory = false}) {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    widget.controller.setSearchQuery(query);
    if (saveHistory) {
      widget.controller.addRecentSearch(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isSearching = controller.searchQuery.trim().isNotEmpty;
    final smartMatches =
        isSearching ? controller.smartSearchMatches : const <SearchMatch>[];
    final results = isSearching
        ? smartMatches.map((m) => m.pair).toList()
        : controller.filteredPairs;
    final topMatch = smartMatches.isNotEmpty ? smartMatches.first : null;

    return SafeArea(
      child: ResponsiveContent(
        child: CustomScrollView(
          slivers: [
            // Header + Smart Search field
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceMd,
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Smart Search',
                                style:
                                    context.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Find opposites instantly — supports synonyms & typos',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isSearching)
                          PopupMenuButton<PairSortOrder>(
                            tooltip: 'Sort order',
                            initialValue: controller.sortOrder,
                            onSelected: controller.setSortOrder,
                            icon: const Icon(Icons.sort_rounded),
                            itemBuilder: (context) => [
                              for (final order in PairSortOrder.values)
                                PopupMenuItem<PairSortOrder>(
                                  value: order,
                                  child: Row(
                                    children: [
                                      if (controller.sortOrder == order)
                                        Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: context.opporColors.wordAccent,
                                        )
                                      else
                                        const SizedBox(width: 18),
                                      const SizedBox(width: 8),
                                      Text('Sort: ${order.label}'),
                                    ],
                                  ),
                                ),
                            ],
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: context.opporColors.wordContainer,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 14,
                                  color: context.opporColors.wordAccent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Best match',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.opporColors.wordAccent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),

                    // Smart Search field
                    TextField(
                      controller: _searchController,
                      onChanged: controller.setSearchQuery,
                      onSubmitted: (val) => controller.addRecentSearch(val),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText:
                            'Try "opposite of brave", "ancent", or "courageous"...',
                        prefixIcon: Icon(
                          Icons.auto_awesome_rounded,
                          color: context.opporColors.wordAccent,
                        ),
                        suffixIcon: isSearching
                            ? IconButton(
                                tooltip: 'Clear search',
                                onPressed: () => _applyQuery(''),
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),

                    // Recent searches & quick suggestions when idle
                    if (!isSearching) ...[
                      const SizedBox(height: AppConstants.spaceSm),
                      if (controller.recentSearches.isNotEmpty) ...[
                        Row(
                          children: [
                            Text(
                              'Recent searches',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: controller.clearRecentSearches,
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              for (final term in controller.recentSearches)
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: InputChip(
                                    label: Text(term),
                                    avatar: const Icon(
                                      Icons.history_rounded,
                                      size: 15,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => _applyQuery(term),
                                    onDeleted: () =>
                                        controller.removeRecentSearch(term),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceXs),
                      ],
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Center(
                                child: Text(
                                  'Try:',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            for (final hint in _smartSuggestions)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ActionChip(
                                  label: Text(hint),
                                  visualDensity: VisualDensity.compact,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  onPressed: () =>
                                      _applyQuery(hint, saveHistory: true),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Instant Opposite Answer Banner
            if (isSearching && topMatch != null && topMatch.isInstantAnswer)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spaceLg,
                    AppConstants.spaceXs,
                    AppConstants.spaceLg,
                    AppConstants.spaceSm,
                  ),
                  child: _InstantOppositeBanner(
                    match: topMatch,
                    isSaved: controller.isSaved(topMatch.pair.id),
                    onToggleSaved: () =>
                        controller.toggleSaved(topMatch.pair.id),
                    onOpenDetail: () {
                      controller.addRecentSearch(controller.searchQuery);
                      showWordDetailScreen(
                        context: context,
                        controller: controller,
                        pair: topMatch.pair,
                        sequence: results,
                      );
                    },
                  ),
                ),
              ),

            // Category horizontal chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: AppConstants.spaceXs),
                child: CategoryChipBar(
                  selectedCategory: controller.exploreCategory,
                  onSelected: controller.setExploreCategory,
                ),
              ),
            ),

            // Secondary filters (Difficulty & POS)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                  AppConstants.spaceLg,
                  AppConstants.spaceXs,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final level in DifficultyLevel.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(level.label),
                            selected: controller.exploreDifficulty == level,
                            onSelected: (selected) =>
                                controller.setExploreDifficulty(
                              selected ? level : null,
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      for (final pos in PartOfSpeech.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(pos.abbreviation),
                            selected: controller.explorePos == pos,
                            onSelected: (selected) =>
                                controller.setExplorePos(
                              selected ? pos : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Result count bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                  AppConstants.spaceLg,
                  AppConstants.spaceSm,
                ),
                child: Row(
                  children: [
                    Text(
                      '${results.length} ${results.length == 1 ? 'pair' : 'pairs'} found',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    if (controller.hasActiveExploreFilters)
                      TextButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          controller.clearExploreFilters();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                        label: const Text('Clear filters'),
                      ),
                  ],
                ),
              ),
            ),

            // Empty state or responsive results grid
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: 'No matching pairs',
                  message:
                      'Try a simpler word, a synonym, or clear your active category and level filters.',
                  actionLabel: 'Reset filters',
                  onAction: () {
                    _searchController.clear();
                    controller.clearExploreFilters();
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  0,
                  AppConstants.spaceLg,
                  AppConstants.space2xl,
                ),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount =
                        constraints.crossAxisExtent >= 940
                            ? 3
                            : constraints.crossAxisExtent >= 600
                                ? 2
                                : 1;

                    if (crossAxisCount == 1) {
                      return SliverList.separated(
                        itemCount: results.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppConstants.spaceSm),
                        itemBuilder: (context, index) {
                          final pair = results[index];
                          final matchLabel = isSearching
                              ? smartMatches[index].matchType.label
                              : null;
                          return OppositePairCard(
                            pair: pair,
                            isSaved: controller.isSaved(pair.id),
                            isMastered: controller.isMastered(pair.id),
                            matchReasonLabel: matchLabel,
                            onSpeak: () => controller.speakPair(pair),
                            onToggleSaved: () =>
                                controller.toggleSaved(pair.id),
                            onTap: () {
                              if (isSearching) {
                                controller.addRecentSearch(
                                  controller.searchQuery,
                                );
                              }
                              showWordDetailScreen(
                                context: context,
                                controller: controller,
                                pair: pair,
                                sequence: results,
                              );
                            },
                          );
                        },
                      );
                    }

                    final rowCount =
                        (results.length / crossAxisCount).ceil();
                    return SliverList.separated(
                      itemCount: rowCount,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceSm),
                      itemBuilder: (context, rowIndex) {
                        final start = rowIndex * crossAxisCount;
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var col = 0; col < crossAxisCount; col++) ...[
                                Expanded(
                                  child: start + col < results.length
                                      ? OppositePairCard(
                                          pair: results[start + col],
                                          isSaved: controller.isSaved(
                                            results[start + col].id,
                                          ),
                                          isMastered: controller.isMastered(
                                            results[start + col].id,
                                          ),
                                          matchReasonLabel: isSearching
                                              ? smartMatches[start + col]
                                                  .matchType
                                                  .label
                                              : null,
                                          onSpeak: () => controller.speakPair(
                                            results[start + col],
                                          ),
                                          onToggleSaved: () =>
                                              controller.toggleSaved(
                                            results[start + col].id,
                                          ),
                                          onTap: () {
                                            if (isSearching) {
                                              controller.addRecentSearch(
                                                controller.searchQuery,
                                              );
                                            }
                                            showWordDetailScreen(
                                              context: context,
                                              controller: controller,
                                              pair: results[start + col],
                                              sequence: results,
                                            );
                                          },
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                if (col < crossAxisCount - 1)
                                  const SizedBox(width: AppConstants.spaceSm),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Spotlight card that reveals the instant opposite answer right above search results.
class _InstantOppositeBanner extends StatelessWidget {
  const _InstantOppositeBanner({
    required this.match,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onOpenDetail,
  });

  final SearchMatch match;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final queryWord = match.spotlightQueryWord;
    final answerWord = match.spotlightAnswerWord;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[oppor.heroStart, oppor.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: oppor.heroStart.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpenDetail,
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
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
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusPill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 13,
                            color: Color(0xFFFFD1B3),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            match.isFuzzy
                                ? 'DID YOU MEAN "$queryWord"?'
                                : 'INSTANT OPPOSITE  •  ${match.matchType.label.toUpperCase()}',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: isSaved ? 'Remove bookmark' : 'Save pair',
                      visualDensity: VisualDensity.compact,
                      onPressed: onToggleSaved,
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_outline_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceXs),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      queryWord,
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Color(0xFF7CEBC5),
                      size: 22,
                    ),
                    Text(
                      answerWord,
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF7CEBC5),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${queryWord == match.pair.opposite ? match.pair.oppositePhonetic : match.pair.wordPhonetic}'
                  '  ↔  '
                  '${answerWord == match.pair.opposite ? match.pair.oppositePhonetic : match.pair.wordPhonetic}'
                  '  •  ${match.pair.partOfSpeech.abbreviation}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  answerWord == match.pair.opposite
                      ? match.pair.oppositeDefinition
                      : match.pair.wordDefinition,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceSm,
                    vertical: AppConstants.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• "${answerWord == match.pair.opposite ? match.pair.wordExample : match.pair.oppositeExample}"',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.92),
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '• "${answerWord == match.pair.opposite ? match.pair.oppositeExample : match.pair.wordExample}"',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFBFF5E0),
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap to view full meanings, examples & pronunciation guide.',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

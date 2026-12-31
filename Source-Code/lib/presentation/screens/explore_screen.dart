import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/word_enums.dart';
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

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final results = controller.filteredPairs;

    return SafeArea(
      child: ResponsiveContent(
        child: CustomScrollView(
          slivers: [
            // Header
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
                                'Explore Opposites',
                                style:
                                    context.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Search by word, meaning, example, or synonym',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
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
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),

                    // Search field
                    TextField(
                      controller: _searchController,
                      onChanged: controller.setSearchQuery,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Try "calm", "ancient", or "temperature"...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: controller.searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  controller.setSearchQuery('');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                    ),
                  ],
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
                child: Row(
                  children: [
                    Expanded(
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
                  ],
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
                      'Try a broader keyword or clear your active category and level filters.',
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
                          return OppositePairCard(
                            pair: pair,
                            isSaved: controller.isSaved(pair.id),
                            isMastered: controller.isMastered(pair.id),
                            onToggleSaved: () =>
                                controller.toggleSaved(pair.id),
                            onTap: () => showWordDetailScreen(
                              context: context,
                              controller: controller,
                              pair: pair,
                              sequence: results,
                            ),
                          );
                        },
                      );
                    }

                    // Dynamic multi-column layout using paired/grouped rows to avoid fixed-height overflow.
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
                                          onToggleSaved: () =>
                                              controller.toggleSaved(
                                            results[start + col].id,
                                          ),
                                          onTap: () => showWordDetailScreen(
                                            context: context,
                                            controller: controller,
                                            pair: results[start + col],
                                            sequence: results,
                                          ),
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

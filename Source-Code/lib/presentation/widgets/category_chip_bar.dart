import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/word_enums.dart';
import 'category_visuals.dart';

class CategoryChipBar extends StatelessWidget {
  const CategoryChipBar({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    this.showAllOption = true,
    this.padding = const EdgeInsets.symmetric(horizontal: AppConstants.spaceLg),
  });

  final WordCategory? selectedCategory;
  final ValueChanged<WordCategory?> onSelected;
  final bool showAllOption;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        children: [
          if (showAllOption)
            Padding(
              padding: const EdgeInsets.only(right: AppConstants.spaceXs),
              child: FilterChip(
                selected: selectedCategory == null,
                showCheckmark: false,
                label: const Text('All'),
                avatar: const Icon(Icons.apps_rounded, size: 16),
                onSelected: (_) => onSelected(null),
              ),
            ),
          for (final category in WordCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: AppConstants.spaceXs),
              child: FilterChip(
                selected: selectedCategory == category,
                showCheckmark: false,
                label: Text(category.label),
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: selectedCategory == category
                      ? context.opporColors.wordAccent
                      : category.accentColor(brightness),
                ),
                onSelected: (selected) {
                  if (selected) {
                    onSelected(category);
                  } else if (showAllOption) {
                    onSelected(null);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

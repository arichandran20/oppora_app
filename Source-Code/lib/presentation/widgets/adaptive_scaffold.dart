import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Responsive scaffold that switches between bottom [NavigationBar] on compact
/// screens and [NavigationRail] (compact or extended) on tablets & desktops.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    required this.pages,
    required this.savedBadgeCount,
    this.railTrailing,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<AppDestination> destinations;
  final List<Widget> pages;
  final int savedBadgeCount;
  final Widget? railTrailing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < AppConstants.compactBreakpoint;
        final isExtended = width >= 1100;

        if (isCompact) {
          return Scaffold(
            body: IndexedStack(index: selectedIndex, children: pages),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: context.opporColors.cardBorder),
                ),
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: [
                  for (var i = 0; i < destinations.length; i++)
                    NavigationDestination(
                      icon: _maybeBadge(
                        i == 4,
                        Icon(destinations[i].icon),
                      ),
                      selectedIcon: _maybeBadge(
                        i == 4,
                        Icon(destinations[i].selectedIcon),
                      ),
                      label: destinations[i].label,
                    ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  border: Border(
                    right: BorderSide(color: context.opporColors.cardBorder),
                  ),
                ),
                child: SafeArea(
                  child: NavigationRail(
                    extended: isExtended,
                    minExtendedWidth: 212,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                    leading: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: AppConstants.spaceMd,
                        horizontal: isExtended ? AppConstants.spaceMd : 0,
                      ),
                      child: _RailBrandHeader(extended: isExtended),
                    ),
                    trailing: railTrailing != null
                        ? Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppConstants.spaceMd,
                                ),
                                child: railTrailing,
                              ),
                            ),
                          )
                        : null,
                    destinations: [
                      for (var i = 0; i < destinations.length; i++)
                        NavigationRailDestination(
                          icon: _maybeBadge(
                            i == 4,
                            Icon(destinations[i].icon),
                          ),
                          selectedIcon: _maybeBadge(
                            i == 4,
                            Icon(destinations[i].selectedIcon),
                          ),
                          label: Text(destinations[i].label),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: IndexedStack(index: selectedIndex, children: pages),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _maybeBadge(bool show, Widget icon) {
    if (!show || savedBadgeCount <= 0) return icon;
    return Badge.count(
      count: savedBadgeCount,
      isLabelVisible: true,
      child: icon,
    );
  }
}

class _RailBrandHeader extends StatelessWidget {
  const _RailBrandHeader({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final mark = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [oppor.heroStart, oppor.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.compare_arrows_rounded,
        color: Colors.white,
        size: 22,
      ),
    );

    if (!extended) return mark;

    return Row(
      children: [
        mark,
        const SizedBox(width: AppConstants.spaceSm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              'Opposite Words',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Centers content cleanly on large screens with responsive horizontal padding.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

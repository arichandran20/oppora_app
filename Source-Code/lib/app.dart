import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'presentation/controllers/oppor_controller.dart';
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/explore_screen.dart';
import 'presentation/screens/flashcards_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/screens/quiz_screen.dart';
import 'presentation/screens/saved_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/adaptive_scaffold.dart';

class OpporApp extends StatefulWidget {
  const OpporApp({
    super.key,
    required this.controller,
    this.showSplash = true,
    this.showOnboarding,
    this.showAuth,
  });

  final OpporController controller;
  final bool showSplash;

  /// Optional override for onboarding visibility. When `null`, follows the
  /// persisted `controller.onboardingCompleted` flag.
  final bool? showOnboarding;

  /// Optional override for auth visibility. When `null`, follows the persisted
  /// `controller.isAuthenticated` state.
  final bool? showAuth;

  @override
  State<OpporApp> createState() => _OpporAppState();
}

class _OpporAppState extends State<OpporApp> {
  late bool _showingSplash;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
  }

  static const List<AppDestination> _destinations = <AppDestination>[
    AppDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppDestination(
      label: 'Explore',
      icon: Icons.search_rounded,
      selectedIcon: Icons.saved_search_rounded,
    ),
    AppDestination(
      label: 'Flashcards',
      icon: Icons.style_outlined,
      selectedIcon: Icons.style_rounded,
    ),
    AppDestination(
      label: 'Quiz',
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz_rounded,
    ),
    AppDestination(
      label: 'Saved',
      icon: Icons.bookmark_outline_rounded,
      selectedIcon: Icons.bookmark_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final shouldShowOnboarding =
            widget.showOnboarding ?? !controller.onboardingCompleted;
        final shouldShowAuth =
            widget.showAuth ?? !controller.isAuthenticated;

        final Widget activeHome;
        if (_showingSplash) {
          activeHome = SplashScreen(
            key: const ValueKey<String>('oppor-splash'),
            onFinished: () {
              if (mounted) {
                setState(() => _showingSplash = false);
              }
            },
          );
        } else if (shouldShowOnboarding) {
          activeHome = OnboardingScreen(
            key: const ValueKey<String>('oppor-onboarding'),
            onCompleted: controller.completeOnboarding,
          );
        } else if (shouldShowAuth) {
          activeHome = AuthScreen(
            key: const ValueKey<String>('oppor-auth'),
            controller: controller,
          );
        } else {
          activeHome = KeyedSubtree(
            key: const ValueKey<String>('oppor-shell'),
            child: AdaptiveScaffold(
              selectedIndex: controller.selectedTabIndex,
              onDestinationSelected: controller.setTab,
              destinations: _destinations,
              savedBadgeCount: controller.savedIds.length,
              railTrailing: IconButton(
                tooltip: 'Switch theme',
                onPressed: controller.cycleThemeMode,
                icon: Icon(
                  switch (controller.themeMode) {
                    ThemeMode.light => Icons.light_mode_outlined,
                    ThemeMode.dark => Icons.dark_mode_outlined,
                    ThemeMode.system => Icons.brightness_auto_outlined,
                  },
                ),
              ),
              pages: <Widget>[
                HomeScreen(controller: controller),
                ExploreScreen(controller: controller),
                FlashcardsScreen(controller: controller),
                QuizScreen(controller: controller),
                SavedScreen(controller: controller),
              ],
            ),
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(
            palette: controller.colorPalette,
            brightness: Brightness.light,
          ),
          darkTheme: AppTheme.build(
            palette: controller.colorPalette,
            brightness: Brightness.dark,
          ),
          themeMode: controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.96, end: 1.0).animate(
                    animation,
                  ),
                  child: child,
                ),
              );
            },
            child: activeHome,
          ),
        );
      },
    );
  }
}

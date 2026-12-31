import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import 'splash_screen.dart';

/// Three-step animated onboarding flow introducing how OPPOR helps learners
/// **Learn**, **Practise**, and **Master** English opposite words.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onCompleted,
  });

  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _floatController;
  int _currentPage = 0;

  static const int _pageCount = 3;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index.clamp(0, _pageCount - 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_currentPage < _pageCount - 1) {
      _goToPage(_currentPage + 1);
    } else {
      widget.onCompleted();
    }
  }

  void _previous() {
    if (_currentPage > 0) {
      _goToPage(_currentPage - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final pageConfigs = <_OnboardingPageData>[
      _OnboardingPageData(
        stepLabel: '01  •  LEARN',
        title: 'Learn with Clear\nExamples & Context',
        subtitle:
            'Explore curated opposite word pairs with plain definitions, pronunciation guides, real sentences, and usage tips.',
        highlights: const <String>[
          '72 curated pairs',
          'Paired examples',
          '6 rich categories',
        ],
        accent: oppor.wordAccent,
        container: oppor.wordContainer,
        secondaryGlow: const Color(0xFF6B7CFF),
      ),
      _OnboardingPageData(
        stepLabel: '02  •  PRACTISE',
        title: 'Practise Actively\nThrough Play',
        subtitle:
            'Flip interactive 3D flashcards with helpful hints and test yourself with multiple-choice, fill-in-the-blank, and true-or-false quizzes.',
        highlights: const <String>[
          '3D flip flashcards',
          '4 quiz modes',
          'Instant feedback',
        ],
        accent: oppor.oppositeAccent,
        container: oppor.oppositeContainer,
        secondaryGlow: const Color(0xFFFFA57E),
      ),
      _OnboardingPageData(
        stepLabel: '03  •  MASTER',
        title: 'Master Opposites\n& Track Progress',
        subtitle:
            'Bookmark tricky pairs to revisit anytime, build a daily learning streak, and watch your vocabulary mastery grow — fully offline.',
        highlights: const <String>[
          'Saved revision decks',
          'Daily goal streaks',
          '100% offline ready',
        ],
        accent: oppor.success,
        container: oppor.successContainer,
        secondaryGlow: const Color(0xFF5ED4AD),
      ),
    ];

    final active = pageConfigs[_currentPage];
    final isLast = _currentPage == _pageCount - 1;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              active.container.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? 0.42
                    : 0.62,
              ),
              context.colors.surface,
              context.colors.surface,
            ],
            stops: const <double>[0.0, 0.48, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  // Top header bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spaceLg,
                      AppConstants.spaceSm,
                      AppConstants.spaceMd,
                      AppConstants.spaceXs,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[oppor.heroStart, oppor.heroEnd],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: OpporaLogoMark(size: 34),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceXs),
                        Text(
                          AppConstants.appName,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const Spacer(),
                        AnimatedOpacity(
                          opacity: isLast ? 0.0 : 1.0,
                          duration: AppConstants.fastDuration,
                          child: IgnorePointer(
                            ignoring: isLast,
                            child: TextButton(
                              onPressed: widget.onCompleted,
                              child: const Text('Skip'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Swipeable 3-page showcase
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pageCount,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final data = pageConfigs[index];
                        return _OnboardingPageContent(
                          data: data,
                          pageIndex: index,
                          floatAnimation: _floatController,
                        );
                      },
                    ),
                  ),

                  // Indicator dots & primary CTA footer
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spaceLg,
                      AppConstants.spaceSm,
                      AppConstants.spaceLg,
                      AppConstants.spaceLg,
                    ),
                    child: Column(
                      children: [
                        // Interactive pill dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _pageCount; i++)
                              GestureDetector(
                                onTap: () => _goToPage(i),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 8,
                                  ),
                                  child: AnimatedContainer(
                                    duration: AppConstants.mediumDuration,
                                    curve: Curves.easeOutCubic,
                                    width: _currentPage == i ? 30 : 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: _currentPage == i
                                          ? active.accent
                                          : active.accent
                                              .withValues(alpha: 0.24),
                                      borderRadius: BorderRadius.circular(
                                        AppConstants.radiusPill,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Action buttons
                        Row(
                          children: [
                            AnimatedSize(
                              duration: AppConstants.fastDuration,
                              curve: Curves.easeOutCubic,
                              child: _currentPage > 0
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        right: AppConstants.spaceSm,
                                      ),
                                      child: IconButton.outlined(
                                        tooltip: 'Previous',
                                        onPressed: _previous,
                                        style: IconButton.styleFrom(
                                          minimumSize: const Size(54, 54),
                                          side: BorderSide(
                                            color: oppor.cardBorder,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _next,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 54),
                                  backgroundColor: active.accent,
                                  foregroundColor:
                                      Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? const Color(0xFF0E121B)
                                          : Colors.white,
                                ),
                                icon: Icon(
                                  isLast
                                      ? Icons.rocket_launch_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                                label: Text(
                                  isLast ? 'Start Learning' : 'Next',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.stepLabel,
    required this.title,
    required this.subtitle,
    required this.highlights,
    required this.accent,
    required this.container,
    required this.secondaryGlow,
  });

  final String stepLabel;
  final String title;
  final String subtitle;
  final List<String> highlights;
  final Color accent;
  final Color container;
  final Color secondaryGlow;
}

class _OnboardingPageContent extends StatelessWidget {
  const _OnboardingPageContent({
    required this.data,
    required this.pageIndex,
    required this.floatAnimation,
  });

  final _OnboardingPageData data;
  final int pageIndex;
  final Animation<double> floatAnimation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceLg,
            vertical: AppConstants.spaceXs,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Custom animated visual illustration
                SizedBox(
                  height: math.min(290, math.max(220, constraints.maxHeight * 0.44)),
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: floatAnimation,
                    builder: (context, _) {
                      final dy =
                          math.sin(floatAnimation.value * math.pi) * 6.0;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Soft tinted backdrop circle
                          Container(
                            width: 240,
                            height: 240,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: <Color>[
                                  data.secondaryGlow.withValues(alpha: 0.22),
                                  data.secondaryGlow.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(0, -dy),
                            child: switch (pageIndex) {
                              0 => _LearnIllustration(data: data),
                              1 => _PractiseIllustration(data: data),
                              _ => _MasterIllustration(data: data),
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppConstants.spaceLg),

                // Step pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: data.container,
                    borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                    border: Border.all(
                      color: data.accent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    data.stepLabel,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: data.accent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),

                // Headline
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.16,
                  ),
                ),
                const SizedBox(height: AppConstants.spaceSm),

                // Description
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Text(
                    data.subtitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spaceMd),

                // Feature highlight pills
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppConstants.spaceXs,
                  runSpacing: AppConstants.spaceXs,
                  children: [
                    for (final item in data.highlights)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardTheme.color,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusPill),
                          border: Border.all(
                            color: context.opporColors.cardBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: data.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item,
                              style: context.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Visual showcase for Screen 1: Learning opposite pairs with clear examples.
class _LearnIllustration extends StatelessWidget {
  const _LearnIllustration({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background tilted secondary card
          Positioned(
            top: -12,
            right: -6,
            left: 18,
            child: Transform.rotate(
              angle: 0.045,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  color: oppor.oppositeContainer.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                  border: Border.all(
                    color: oppor.oppositeAccent.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          ),
          // Primary preview card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              side: BorderSide(
                color: data.accent.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          decoration: BoxDecoration(
                            color: oppor.wordContainer,
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'WORD',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.wordAccent,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ancient',
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: oppor.onWordContainer,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '/ˈeɪnʃənt/',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.onWordContainer
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color,
                            shape: BoxShape.circle,
                            border: Border.all(color: oppor.cardBorder),
                          ),
                          child: Icon(
                            Icons.compare_arrows_rounded,
                            size: 16,
                            color: data.accent,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spaceSm),
                          decoration: BoxDecoration(
                            color: oppor.oppositeContainer,
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OPPOSITE',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.oppositeAccent,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Modern',
                                style: context.textTheme.titleLarge?.copyWith(
                                  color: oppor.onOppositeContainer,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '/ˈmɒdərn/',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: oppor.onOppositeContainer
                                      .withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spaceSm),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: Text.rich(
                      TextSpan(
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                        children: [
                          const TextSpan(text: '"The museum blends '),
                          TextSpan(
                            text: 'modern',
                            style: TextStyle(
                              color: oppor.oppositeAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(text: ' glass walls with '),
                          TextSpan(
                            text: 'ancient',
                            style: TextStyle(
                              color: oppor.wordAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(text: ' stone."'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating tip badge
          Positioned(
            bottom: -14,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: oppor.warningContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                border: Border.all(
                  color: oppor.warning.withValues(alpha: 0.4),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 14,
                    color: oppor.warning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Usage tip included',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: oppor.warning,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual showcase for Screen 2: Flashcards & interactive quiz preview.
class _PractiseIllustration extends StatelessWidget {
  const _PractiseIllustration({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Back flashcard peeking at left
          Transform.translate(
            offset: const Offset(-14, -8),
            child: Transform.rotate(
              angle: -0.075,
              child: Container(
                height: 184,
                padding: const EdgeInsets.all(AppConstants.spaceMd),
                decoration: BoxDecoration(
                  color: oppor.wordContainer,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                  border: Border.all(
                    color: oppor.wordAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Icon(
                    Icons.style_rounded,
                    color: oppor.wordAccent,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
          // Foreground mini quiz card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              side: BorderSide(
                color: data.accent.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                          color: oppor.oppositeContainer,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusPill),
                        ),
                        child: Text(
                          'QUICK QUIZ',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: oppor.oppositeAccent,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Opposite of "Brave"?',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  _MiniQuizChoice(
                    label: 'Cowardly',
                    letter: 'A',
                    isCorrect: true,
                    oppor: oppor,
                  ),
                  const SizedBox(height: 6),
                  _MiniQuizChoice(
                    label: 'Fearless',
                    letter: 'B',
                    isCorrect: false,
                    oppor: oppor,
                  ),
                  const SizedBox(height: 6),
                  _MiniQuizChoice(
                    label: 'Steady',
                    letter: 'C',
                    isCorrect: false,
                    oppor: oppor,
                  ),
                ],
              ),
            ),
          ),
          // Floating flip pill
          Positioned(
            bottom: -14,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: oppor.wordAccent,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: oppor.wordAccent.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.flip_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Flip to reveal hint',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniQuizChoice extends StatelessWidget {
  const _MiniQuizChoice({
    required this.label,
    required this.letter,
    required this.isCorrect,
    required this.oppor,
  });

  final String label;
  final String letter;
  final bool isCorrect;
  final OpporColors oppor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isCorrect
            ? oppor.successContainer.withValues(alpha: 0.85)
            : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        border: Border.all(
          color: isCorrect ? oppor.success : oppor.cardBorder,
          width: isCorrect ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isCorrect ? oppor.success : oppor.wordContainer,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Center(
              child: Text(
                letter,
                style: context.textTheme.labelSmall?.copyWith(
                  color: isCorrect ? Colors.white : oppor.wordAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                fontWeight: isCorrect ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          if (isCorrect)
            Icon(Icons.check_circle_rounded, size: 18, color: oppor.success),
        ],
      ),
    );
  }
}

/// Visual showcase for Screen 3: Progress ring, streak & saved revision mastery.
class _MasterIllustration extends StatelessWidget {
  const _MasterIllustration({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              side: BorderSide(
                color: data.accent.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              child: Row(
                children: [
                  ProgressRing(
                    progress: 0.84,
                    size: 92,
                    strokeWidth: 9,
                    activeColor: oppor.success,
                    trackColor: oppor.successContainer,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '84%',
                          style: context.textTheme.titleLarge?.copyWith(
                            color: oppor.success,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          'Mastered',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MiniProgressRow(
                          label: 'Daily Life',
                          value: 0.95,
                          color: oppor.wordAccent,
                        ),
                        const SizedBox(height: 10),
                        _MiniProgressRow(
                          label: 'Emotions',
                          value: 0.8,
                          color: oppor.oppositeAccent,
                        ),
                        const SizedBox(height: 10),
                        _MiniProgressRow(
                          label: 'Education',
                          value: 0.65,
                          color: oppor.success,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating streak pill
          Positioned(
            top: -14,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: oppor.oppositeContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                border: Border.all(
                  color: oppor.oppositeAccent.withValues(alpha: 0.4),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 14,
                    color: oppor.oppositeAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '7-day streak',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: oppor.oppositeAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Floating saved pill
          Positioned(
            bottom: -14,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: oppor.wordContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                border: Border.all(
                  color: oppor.wordAccent.withValues(alpha: 0.35),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_rounded,
                    size: 14,
                    color: oppor.wordAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Saved to revisit',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: oppor.wordAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProgressRow extends StatelessWidget {
  const _MiniProgressRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

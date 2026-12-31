import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

/// Animated launch splash screen featuring the custom Oppora emblem,
/// animated ambient gradient background, tagline, and smooth transition.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2400),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;
  late final AnimationController _progressController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoRotate;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _badgeFade;
  late final Animation<double> _footerFade;
  late final Animation<double> _progressCurve;

  Timer? _autoFinishTimer;
  bool _hasFinished = false;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.52, curve: Curves.easeOutBack),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.32, curve: Curves.easeOut),
    );

    _logoRotate = Tween<double>(begin: -0.14, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.28, 0.65, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.28, 0.68, curve: Curves.easeOutCubic),
      ),
    );

    _badgeFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.42, 0.78, curve: Curves.easeOut),
    );

    _taglineFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.48, 0.85, curve: Curves.easeOut),
    );

    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.24),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.62, 1.0, curve: Curves.easeOut),
    );

    _progressCurve = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    );

    _entranceController.forward();
    _progressController.forward();

    _autoFinishTimer = Timer(widget.duration, _complete);
  }

  void _complete() {
    if (_hasFinished || !mounted) return;
    _hasFinished = true;
    _autoFinishTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _autoFinishTimer?.cancel();
    _entranceController.dispose();
    _ambientController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradTop = isDark ? const Color(0xFF131A4A) : const Color(0xFF21319E);
    final gradMid = isDark ? const Color(0xFF261E66) : oppor.heroStart;
    final gradBottom = isDark ? const Color(0xFF3E1C6B) : oppor.heroEnd;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _complete,
      child: Scaffold(
        body: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[
            _ambientController,
            _entranceController,
            _progressController,
          ]),
          builder: (context, _) {
            final wave = _ambientController.value;
            final pulse = 1.0 + (math.sin(wave * math.pi) * 0.06);

            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    Color.lerp(gradTop, gradMid, wave * 0.35)!,
                    Color.lerp(gradMid, gradBottom, wave * 0.25)!,
                    Color.lerp(gradBottom, gradTop, wave * 0.2)!,
                  ],
                  stops: const <double>[0.0, 0.52, 1.0],
                  begin: Alignment(-0.8 + wave * 0.4, -1.0),
                  end: Alignment(0.8 - wave * 0.3, 1.0),
                ),
              ),
              child: Stack(
                children: [
                  // Floating ambient coral-warm orb (top-right, represents "Opposite")
                  Positioned(
                    top: -90 + wave * 28,
                    right: -70 + wave * 18,
                    child: _AmbientGlowOrb(
                      size: 290,
                      color: const Color(0xFFFF8A6B).withValues(alpha: 0.22),
                    ),
                  ),
                  // Floating ambient mint-teal orb (bottom-left, represents "Mastery")
                  Positioned(
                    bottom: -110 + (1 - wave) * 24,
                    left: -80 + wave * 22,
                    child: _AmbientGlowOrb(
                      size: 320,
                      color: const Color(0xFF5ED4AD).withValues(alpha: 0.2),
                    ),
                  ),
                  // Subtle geometric contrast grid rings
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _BackdropRingsPainter(progress: wave),
                    ),
                  ),

                  // Foreground centered content
                  SafeArea(
                    child: Column(
                      children: [
                        const Spacer(flex: 3),

                        // Oppora Logo emblem with pulsing aura
                        FadeTransition(
                          opacity: _logoFade,
                          child: ScaleTransition(
                            scale: _logoScale,
                            child: Transform.rotate(
                              angle: _logoRotate.value,
                              child: SizedBox(
                                width: 152,
                                height: 152,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: pulse,
                                      child: Container(
                                        width: 142,
                                        height: 142,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.2),
                                            width: 1.5,
                                          ),
                                          gradient: RadialGradient(
                                            colors: <Color>[
                                              Colors.white
                                                  .withValues(alpha: 0.16),
                                              Colors.white
                                                  .withValues(alpha: 0.0),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const OpporaLogoMark(size: 108),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),

                        // Main Wordmark
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: Text(
                              AppConstants.appName,
                              style: context.textTheme.displayMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 6.5,
                                height: 1.05,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm),

                        // Domain badge
                        FadeTransition(
                          opacity: _badgeFade,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.26),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 14,
                                  color: Color(0xFFFFC18A),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${AppConstants.domainName.toUpperCase()}  •  ENGLISH OPPOSITES',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),

                        // Tagline
                        FadeTransition(
                          opacity: _taglineFade,
                          child: SlideTransition(
                            position: _taglineSlide,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppConstants.spaceLg,
                                ),
                                child: Text(
                                  'Learn words by contrast —\nwith examples, flashcards & quizzes',
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.bodyLarge?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const Spacer(flex: 4),

                        // Bottom smooth loading bar & subtle hint
                        FadeTransition(
                          opacity: _footerFade,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppConstants.space2xl,
                              0,
                              AppConstants.space2xl,
                              AppConstants.spaceXl,
                            ),
                            child: Column(
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 168),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusPill,
                                    ),
                                    child: Container(
                                      height: 4,
                                      color:
                                          Colors.white.withValues(alpha: 0.18),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: FractionallySizedBox(
                                          widthFactor: _progressCurve.value
                                              .clamp(0.05, 1.0),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: <Color>[
                                                  Color(0xFF7CEBC5),
                                                  Colors.white,
                                                  Color(0xFFFFB299),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppConstants.spaceSm),
                                Text(
                                  'Tap anywhere to continue',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Reusable vector **Oppora** brand mark representing dual opposing concepts
/// balanced inside a frosted rounded emblem.
class OpporaLogoMark extends StatelessWidget {
  const OpporaLogoMark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          colors: <Color>[
            Colors.white.withValues(alpha: 0.24),
            Colors.white.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.38),
          width: 1.8,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF0B1038).withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _OpporaMarkPainter(),
      ),
    );
  }
}

class _OpporaMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // Outer subtle dual contrast arcs (forming a stylized "O" for Oppora)
    final ringRadius = w * 0.31;
    final ringRect = Rect.fromCircle(center: center, radius: ringRadius);

    final leftArcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.082
      ..strokeCap = StrokeCap.round;

    final rightArcPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[Color(0xFFFFB299), Color(0xFFFF7A59)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(ringRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.082
      ..strokeCap = StrokeCap.round;

    // Left cool arc
    canvas.drawArc(
      ringRect,
      math.pi * 0.62,
      math.pi * 0.76,
      false,
      leftArcPaint,
    );
    // Right warm opposite arc
    canvas.drawArc(
      ringRect,
      -math.pi * 0.38,
      math.pi * 0.76,
      false,
      rightArcPaint,
    );

    // Opposing inner directional arrows
    final arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final warmArrowPaint = Paint()
      ..color = const Color(0xFF7CEBC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Upper arrow pointing right →
    final yTop = h * 0.43;
    final leftX = w * 0.36;
    final rightX = w * 0.64;
    final tip = w * 0.075;
    final topPath = Path()
      ..moveTo(leftX, yTop)
      ..lineTo(rightX, yTop)
      ..moveTo(rightX - tip, yTop - tip * 0.85)
      ..lineTo(rightX, yTop)
      ..lineTo(rightX - tip, yTop + tip * 0.85);
    canvas.drawPath(topPath, arrowPaint);

    // Lower arrow pointing left ←
    final yBot = h * 0.57;
    final botPath = Path()
      ..moveTo(rightX, yBot)
      ..lineTo(leftX, yBot)
      ..moveTo(leftX + tip, yBot - tip * 0.85)
      ..lineTo(leftX, yBot)
      ..lineTo(leftX + tip, yBot + tip * 0.85);
    canvas.drawPath(botPath, warmArrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AmbientGlowOrb extends StatelessWidget {
  const _AmbientGlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackdropRingsPainter extends CustomPainter {
  const _BackdropRingsPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.43);
    final baseRadius = math.min(size.width, size.height) * 0.24;

    for (var i = 1; i <= 3; i++) {
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.075 / i)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      final radius = baseRadius * (i * 0.72 + progress * 0.08);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_BackdropRingsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

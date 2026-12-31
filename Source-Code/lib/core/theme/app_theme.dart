import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Selectable Material 3 color palettes available across light & dark modes.
enum AppColorPalette {
  indigo('indigo', 'Indigo Pulse', 'Classic sapphire & coral contrast'),
  emerald('emerald', 'Emerald Grove', 'Fresh forest teal & warm amber'),
  sunset('sunset', 'Sunset Coral', 'Vibrant terracotta & plum accents'),
  violet('violet', 'Royal Violet', 'Deep amethyst & mint highlights');

  const AppColorPalette(this.id, this.label, this.subtitle);

  final String id;
  final String label;
  final String subtitle;

  Color get previewPrimary {
    return switch (this) {
      AppColorPalette.indigo => const Color(0xFF3347C8),
      AppColorPalette.emerald => const Color(0xFF0E7A65),
      AppColorPalette.sunset => const Color(0xFFC94B38),
      AppColorPalette.violet => const Color(0xFF6A3AC8),
    };
  }

  Color get previewSecondary {
    return switch (this) {
      AppColorPalette.indigo => const Color(0xFFD95338),
      AppColorPalette.emerald => const Color(0xFFD9821E),
      AppColorPalette.sunset => const Color(0xFF6E3B8C),
      AppColorPalette.violet => const Color(0xFF10917A),
    };
  }

  static AppColorPalette fromId(String id) {
    return AppColorPalette.values.firstWhere(
      (palette) => palette.id == id,
      orElse: () => AppColorPalette.indigo,
    );
  }
}

/// Semantic color tokens tailored to OPPOR's contrast-based word learning UI.
@immutable
class OpporColors extends ThemeExtension<OpporColors> {
  const OpporColors({
    required this.wordAccent,
    required this.wordContainer,
    required this.onWordContainer,
    required this.oppositeAccent,
    required this.oppositeContainer,
    required this.onOppositeContainer,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.cardBorder,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color wordAccent;
  final Color wordContainer;
  final Color onWordContainer;
  final Color oppositeAccent;
  final Color oppositeContainer;
  final Color onOppositeContainer;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color cardBorder;
  final Color heroStart;
  final Color heroEnd;

  static const OpporColors light = OpporColors(
    wordAccent: Color(0xFF3347C8),
    wordContainer: Color(0xFFEEF0FF),
    onWordContainer: Color(0xFF1F2D8C),
    oppositeAccent: Color(0xFFD95338),
    oppositeContainer: Color(0xFFFFEFEA),
    onOppositeContainer: Color(0xFF8A2B18),
    success: Color(0xFF118A68),
    successContainer: Color(0xFFE5F6F0),
    warning: Color(0xFFC47A12),
    warningContainer: Color(0xFFFFF4E0),
    danger: Color(0xFFC83447),
    dangerContainer: Color(0xFFFFEBEF),
    cardBorder: Color(0xFFE3E7F2),
    heroStart: Color(0xFF2F43C2),
    heroEnd: Color(0xFF5639B8),
  );

  static const OpporColors dark = OpporColors(
    wordAccent: Color(0xFFAAB5FF),
    wordContainer: Color(0xFF232B52),
    onWordContainer: Color(0xFFE1E5FF),
    oppositeAccent: Color(0xFFFF9B84),
    oppositeContainer: Color(0xFF422520),
    onOppositeContainer: Color(0xFFFFDFD6),
    success: Color(0xFF5ED4AD),
    successContainer: Color(0xFF17382F),
    warning: Color(0xFFF3B85A),
    warningContainer: Color(0xFF3B2D17),
    danger: Color(0xFFFF8C9A),
    dangerContainer: Color(0xFF401E25),
    cardBorder: Color(0xFF2A3142),
    heroStart: Color(0xFF263599),
    heroEnd: Color(0xFF452C94),
  );

  static OpporColors forPalette(
    AppColorPalette palette,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    return switch (palette) {
      AppColorPalette.indigo => isDark ? dark : light,
      AppColorPalette.emerald => isDark
          ? const OpporColors(
              wordAccent: Color(0xFF6FE0C2),
              wordContainer: Color(0xFF16352F),
              onWordContainer: Color(0xFFD5FAF0),
              oppositeAccent: Color(0xFFFFC178),
              oppositeContainer: Color(0xFF3D2D18),
              onOppositeContainer: Color(0xFFFFEBD1),
              success: Color(0xFF5ED4AD),
              successContainer: Color(0xFF17382F),
              warning: Color(0xFFF3B85A),
              warningContainer: Color(0xFF3B2D17),
              danger: Color(0xFFFF8C9A),
              dangerContainer: Color(0xFF401E25),
              cardBorder: Color(0xFF233834),
              heroStart: Color(0xFF0A6656),
              heroEnd: Color(0xFF115E75),
            )
          : const OpporColors(
              wordAccent: Color(0xFF0E7A65),
              wordContainer: Color(0xFFE3F6F1),
              onWordContainer: Color(0xFF0A4D40),
              oppositeAccent: Color(0xFFC96F12),
              oppositeContainer: Color(0xFFFFF2E2),
              onOppositeContainer: Color(0xFF7A3F06),
              success: Color(0xFF118A68),
              successContainer: Color(0xFFE5F6F0),
              warning: Color(0xFFC47A12),
              warningContainer: Color(0xFFFFF4E0),
              danger: Color(0xFFC83447),
              dangerContainer: Color(0xFFFFEBEF),
              cardBorder: Color(0xFFDCECE7),
              heroStart: Color(0xFF0C7460),
              heroEnd: Color(0xFF0F6B8C),
            ),
      AppColorPalette.sunset => isDark
          ? const OpporColors(
              wordAccent: Color(0xFFFFA596),
              wordContainer: Color(0xFF3F2321),
              onWordContainer: Color(0xFFFFDFDA),
              oppositeAccent: Color(0xFFD8A8FF),
              oppositeContainer: Color(0xFF322142),
              onOppositeContainer: Color(0xFFF0DFFF),
              success: Color(0xFF5ED4AD),
              successContainer: Color(0xFF17382F),
              warning: Color(0xFFF3B85A),
              warningContainer: Color(0xFF3B2D17),
              danger: Color(0xFFFF8C9A),
              dangerContainer: Color(0xFF401E25),
              cardBorder: Color(0xFF3D2B2E),
              heroStart: Color(0xFFA6372C),
              heroEnd: Color(0xFF632B78),
            )
          : const OpporColors(
              wordAccent: Color(0xFFC94B38),
              wordContainer: Color(0xFFFFEEEB),
              onWordContainer: Color(0xFF7F2316),
              oppositeAccent: Color(0xFF6E3B8C),
              oppositeContainer: Color(0xFFF4ECFA),
              onOppositeContainer: Color(0xFF431E59),
              success: Color(0xFF118A68),
              successContainer: Color(0xFFE5F6F0),
              warning: Color(0xFFC47A12),
              warningContainer: Color(0xFFFFF4E0),
              danger: Color(0xFFC83447),
              dangerContainer: Color(0xFFFFEBEF),
              cardBorder: Color(0xFFF0E1DF),
              heroStart: Color(0xFFC94B38),
              heroEnd: Color(0xFF733287),
            ),
      AppColorPalette.violet => isDark
          ? const OpporColors(
              wordAccent: Color(0xFFC8AEFF),
              wordContainer: Color(0xFF2D234A),
              onWordContainer: Color(0xFFECE3FF),
              oppositeAccent: Color(0xFF6FE3CE),
              oppositeContainer: Color(0xFF173632),
              onOppositeContainer: Color(0xFFD5FAF2),
              success: Color(0xFF5ED4AD),
              successContainer: Color(0xFF17382F),
              warning: Color(0xFFF3B85A),
              warningContainer: Color(0xFF3B2D17),
              danger: Color(0xFFFF8C9A),
              dangerContainer: Color(0xFF401E25),
              cardBorder: Color(0xFF322947),
              heroStart: Color(0xFF562FA3),
              heroEnd: Color(0xFF1E5F78),
            )
          : const OpporColors(
              wordAccent: Color(0xFF6A3AC8),
              wordContainer: Color(0xFFF1EBFF),
              onWordContainer: Color(0xFF3F1C85),
              oppositeAccent: Color(0xFF0E8772),
              oppositeContainer: Color(0xFFE3F7F3),
              onOppositeContainer: Color(0xFF085245),
              success: Color(0xFF118A68),
              successContainer: Color(0xFFE5F6F0),
              warning: Color(0xFFC47A12),
              warningContainer: Color(0xFFFFF4E0),
              danger: Color(0xFFC83447),
              dangerContainer: Color(0xFFFFEBEF),
              cardBorder: Color(0xFFE6DFF2),
              heroStart: Color(0xFF6A3AC8),
              heroEnd: Color(0xFF196E8A),
            ),
    };
  }

  @override
  OpporColors copyWith({
    Color? wordAccent,
    Color? wordContainer,
    Color? onWordContainer,
    Color? oppositeAccent,
    Color? oppositeContainer,
    Color? onOppositeContainer,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? cardBorder,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return OpporColors(
      wordAccent: wordAccent ?? this.wordAccent,
      wordContainer: wordContainer ?? this.wordContainer,
      onWordContainer: onWordContainer ?? this.onWordContainer,
      oppositeAccent: oppositeAccent ?? this.oppositeAccent,
      oppositeContainer: oppositeContainer ?? this.oppositeContainer,
      onOppositeContainer: onOppositeContainer ?? this.onOppositeContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      cardBorder: cardBorder ?? this.cardBorder,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  OpporColors lerp(ThemeExtension<OpporColors>? other, double t) {
    if (other is! OpporColors) return this;
    return OpporColors(
      wordAccent: Color.lerp(wordAccent, other.wordAccent, t)!,
      wordContainer: Color.lerp(wordContainer, other.wordContainer, t)!,
      onWordContainer: Color.lerp(onWordContainer, other.onWordContainer, t)!,
      oppositeAccent: Color.lerp(oppositeAccent, other.oppositeAccent, t)!,
      oppositeContainer:
          Color.lerp(oppositeContainer, other.oppositeContainer, t)!,
      onOppositeContainer:
          Color.lerp(onOppositeContainer, other.onOppositeContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

extension OpporThemeContext on BuildContext {
  OpporColors get opporColors =>
      Theme.of(this).extension<OpporColors>() ?? OpporColors.light;

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;
}

abstract final class AppTheme {
  static const Color seedColor = Color(0xFF3347C8);

  static ThemeData get light =>
      build(palette: AppColorPalette.indigo, brightness: Brightness.light);

  static ThemeData get dark =>
      build(palette: AppColorPalette.indigo, brightness: Brightness.dark);

  static ThemeData build({
    required AppColorPalette palette,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final oppor = OpporColors.forPalette(palette, brightness);

    final Color surface = switch (palette) {
      AppColorPalette.indigo =>
        isDark ? const Color(0xFF0E121B) : const Color(0xFFF6F7FC),
      AppColorPalette.emerald =>
        isDark ? const Color(0xFF0C1513) : const Color(0xFFF3F9F7),
      AppColorPalette.sunset =>
        isDark ? const Color(0xFF160F10) : const Color(0xFFFCF6F4),
      AppColorPalette.violet =>
        isDark ? const Color(0xFF110E1A) : const Color(0xFFF7F5FC),
    };

    final Color cardSurface = switch (palette) {
      AppColorPalette.indigo =>
        isDark ? const Color(0xFF171C28) : const Color(0xFFFFFFFF),
      AppColorPalette.emerald =>
        isDark ? const Color(0xFF14211E) : const Color(0xFFFFFFFF),
      AppColorPalette.sunset =>
        isDark ? const Color(0xFF211719) : const Color(0xFFFFFFFF),
      AppColorPalette.violet =>
        isDark ? const Color(0xFF1B1628) : const Color(0xFFFFFFFF),
    };

    final scheme = ColorScheme.fromSeed(
      seedColor: palette.previewPrimary,
      brightness: brightness,
      secondary: oppor.oppositeAccent,
      tertiary: oppor.success,
      surface: surface,
    );

    return _buildTheme(scheme, oppor, cardSurface);
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    OpporColors opporColors,
    Color cardSurface,
  ) {
    final isDark = scheme.brightness == Brightness.dark;
    final baseText =
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;

    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.12,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.18,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.45),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[opporColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          side: BorderSide(color: opporColors.cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: opporColors.wordContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? opporColors.wordAccent : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? opporColors.wordAccent : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface,
        indicatorColor: opporColors.wordContainer,
        selectedIconTheme: IconThemeData(color: opporColors.wordAccent),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: opporColors.wordAccent,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: opporColors.cardBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          ),
          textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        ),
        side: BorderSide(color: opporColors.cardBorder),
        backgroundColor: cardSurface,
        selectedColor: opporColors.wordContainer,
        labelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: opporColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: opporColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: opporColors.wordAccent, width: 1.6),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: opporColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusXl),
          ),
        ),
      ),
    );
  }
}

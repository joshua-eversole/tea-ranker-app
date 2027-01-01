import 'package:flutter/material.dart';

import 'tea_theme.dart';

export 'tea_theme.dart';

abstract final class AppColors {
  static const cream = Color(0xFFFAF3E0);
  static const chocolate = Color(0xFF8D6E63);
  static const seed = Color(0xFFD4B59E);
  static const boba = Color(0xFF2C1E16);
  static const bobaWatching = Color(0xFF1A110C);
  static const sugarRed = Color(0xFFE53935);
  static const iceBlue = Color(0xFF1E88E5);

  static const gradeS = Color(0xFFE6B422);
  static const gradeSOn = Color(0xFF2C1E16);
  static const gradeAPlus = Color(0xFF43A047);
  static const gradeA = Color(0xFF2E7D32);
  static const gradeAMinus = Color(0xFF1B5E20);
  static const gradeBPlus = Color(0xFF1E88E5);
  static const gradeB = Color(0xFF1565C0);
  static const gradeBMinus = Color(0xFF0D47A1);
  static const gradeCPlus = Color(0xFFFB8C00);
  static const gradeC = Color(0xFFEF6C00);
  static const gradeCMinus = Color(0xFFE65100);
  static const gradeDPlus = Color(0xFFE53935);
  static const gradeD = Color(0xFFC62828);
  static const gradeDMinus = Color(0xFF8E0000);

  /// Darker than D−; white letter still reads on cream.
  static const gradeF = Color(0xFF4A0000);
}

abstract final class AppRadii {
  static const card = 24.0;
  static const chip = 999.0;
}

/// Cream cards with a seed-tinted sibling for stats / emphasis.
abstract final class AppSurfaces {
  static const card = AppColors.cream;
  static final cardTint = Color.lerp(AppColors.cream, AppColors.seed, 0.42)!;
  static final bone = AppColors.seed.withValues(alpha: 0.42);
  static final boneHighlight = AppColors.seed.withValues(alpha: 0.72);
}

abstract final class AppLayout {
  /// At or below this width the cream column fills the viewport (phone PWA).
  static const phoneFillBreakpoint = 700.0;

  /// Cap on wide desktop only — large enough for modern phones, not a dashboard.
  static const maxContentWidth = 480.0;
  static const addSlotSize = 64.0;
  static const addSlotOverhang = 12.0;
  static const barContentHeight = addSlotSize - addSlotOverhang; // 52
  static const historyGradeSize = 48.0;

  /// ~50% larger than history cards, for the drink overview sheet.
  static const overviewGradeSize = 72.0;
  static const shopHeaderGradeSize = 64.0;
  static const minTap = 44.0;
}

ThemeData buildTeaTheme({TeaThemeMood mood = TeaThemeMood.milkTea}) {
  const family = 'Nunito';
  final t = TeaThemeTokens.forMood(mood);
  final base = ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: t.accent,
      brightness: t.brightness,
      primary: t.accent,
      onPrimary: t.onAccent,
      secondary: t.muted,
      surface: t.surface,
      onSurface: t.ink,
      surfaceContainerLowest: t.surface,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surfaceAlt,
      surfaceContainerHigh: t.accentSoft,
      outlineVariant: t.borderColor,
    ),
    scaffoldBackgroundColor: t.canvas,
    extensions: <ThemeExtension<dynamic>>[t],
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(
          fontFamily: family,
          bodyColor: t.ink,
          displayColor: t.ink,
        )
        .copyWith(
          titleLarge: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: t.ink,
          ),
          titleMedium: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: t.ink,
          ),
          bodyLarge: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w400,
            fontSize: 16,
            color: t.ink,
          ),
          bodyMedium: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: t.ink,
          ),
          labelLarge: TextStyle(
            fontFamily: family,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: t.ink,
          ),
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: t.canvas,
      foregroundColor: t.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w700,
        fontSize: 20,
        color: t.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      elevation: t.cardElevation,
      shadowColor: t.shadowColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.cardRadius),
        side: BorderSide(color: t.borderColor, width: t.borderWidth),
      ),
      margin: EdgeInsets.zero,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(t.cardRadius),
        side: BorderSide(color: t.borderColor, width: t.borderWidth),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(t.cardRadius),
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: t.borderColor, thickness: 1),
    chipTheme: ChipThemeData(
      backgroundColor: t.surfaceAlt,
      selectedColor: t.accent,
      labelStyle: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w500,
        color: t.ink,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: family,
        fontWeight: FontWeight.w600,
        color: t.onAccent,
      ),
      shape: const StadiumBorder(),
      side: BorderSide(color: t.borderColor),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: t.accent,
      thumbColor: t.accent,
      inactiveTrackColor: t.surfaceAlt,
      overlayColor: t.accent.withValues(alpha: 0.14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return t.onAccent;
        return t.muted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return t.accent;
        return t.surfaceAlt;
      }),
      trackOutlineColor: WidgetStateProperty.all(t.borderColor),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.accent,
        foregroundColor: t.onAccent,
        minimumSize: const Size(AppLayout.minTap, AppLayout.minTap),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: family,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.accent,
        textStyle: const TextStyle(
          fontFamily: family,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surfaceAlt,
      hintStyle: TextStyle(color: t.muted, fontFamily: family),
      labelStyle: TextStyle(color: t.muted, fontFamily: family),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: t.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: t.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: t.accent, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.ink,
      contentTextStyle: TextStyle(
        fontFamily: family,
        color: t.surface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Five tea-inspired visual moods selectable from Profile → Appearance.
enum TeaThemeMood {
  milkTea('milk_tea'),
  whiteTea('white_tea'),
  honeyOolong('honey_oolong'),
  matcha('matcha'),
  roastedPuer('roasted_puer');

  const TeaThemeMood(this.storageKey);

  final String storageKey;

  static TeaThemeMood fromStorageKey(String? raw) {
    for (final mood in TeaThemeMood.values) {
      if (mood.storageKey == raw) return mood;
    }
    return TeaThemeMood.milkTea;
  }
}

/// Theme-aware surface, typography, border, and depth tokens for all 5 moods.
@immutable
class TeaThemeTokens extends ThemeExtension<TeaThemeTokens> {
  const TeaThemeTokens({
    required this.mood,
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.navBg,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.accentActive,
    required this.onAccent,
    required this.accentSoft,
    required this.borderColor,
    required this.borderWidth,
    required this.cardRadius,
    required this.cardElevation,
    required this.shadowColor,
  });

  final TeaThemeMood mood;
  final Brightness brightness;
  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color navBg;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color accentActive;
  final Color onAccent;
  final Color accentSoft;
  final Color borderColor;
  final double borderWidth;
  final double cardRadius;
  final double cardElevation;
  final Color shadowColor;

  bool get isDark => brightness == Brightness.dark;

  Color get cardTint =>
      Color.lerp(surface, accentSoft, isDark ? 0.55 : 0.45)!;

  Color get bone => surfaceAlt;

  Color get boneHighlight => accentSoft;

  /// Adapts a pastel light-mode wash (grade, brand, or friend card) to the
  /// active mood so dark mode stays rich and readable while light modes keep
  /// their signature tint.
  Color adaptWash(Color lightWash, {Color? sourceHue}) {
    if (isDark) {
      final hue = sourceHue ?? lightWash;
      return Color.lerp(surface, hue, 0.26)!;
    }
    if (mood == TeaThemeMood.milkTea) return lightWash;
    return Color.lerp(lightWash, surface, 0.16)!;
  }

  /// Adapts a light-mode avatar fill (friend card) to the active mood.
  Color adaptAvatarWash(Color lightFill, {Color? sourceHue}) {
    if (isDark) {
      final hue = sourceHue ?? lightFill;
      return Color.lerp(surfaceAlt, hue, 0.55)!;
    }
    return lightFill;
  }

  static const milkTea = TeaThemeTokens(
    mood: TeaThemeMood.milkTea,
    brightness: Brightness.light,
    canvas: Color(0xFFF7EFE0),
    surface: Color(0xFFFFFDF8),
    surfaceAlt: Color(0xFFEFE3CE),
    navBg: Color(0xFFF1E4CE),
    ink: Color(0xFF2C1E16),
    muted: Color(0xFF8D6E63),
    accent: Color(0xFF2C1E16),
    accentActive: Color(0xFF1A110C),
    onAccent: Color(0xFFFFFDF8),
    accentSoft: Color(0xFFEAD9C3),
    borderColor: Color(0x388D6E63),
    borderWidth: 1.0,
    cardRadius: 22.0,
    cardElevation: 2.0,
    shadowColor: Color(0x182C1E16),
  );

  static const whiteTea = TeaThemeTokens(
    mood: TeaThemeMood.whiteTea,
    brightness: Brightness.light,
    canvas: Color(0xFFF7F6F3),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0EEE9),
    navBg: Color(0xFFFFFFFF),
    ink: Color(0xFF1F1B18),
    muted: Color(0xFF6F6861),
    accent: Color(0xFF2B231D),
    accentActive: Color(0xFF16120F),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFECE9E2),
    borderColor: Color(0x1A1F1B18),
    borderWidth: 1.0,
    cardRadius: 18.0,
    cardElevation: 1.5,
    shadowColor: Color(0x0E000000),
  );

  static const honeyOolong = TeaThemeTokens(
    mood: TeaThemeMood.honeyOolong,
    brightness: Brightness.light,
    canvas: Color(0xFFFFF8E7),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFECC7),
    navBg: Color(0xFFFFECC7),
    ink: Color(0xFF2B1B12),
    muted: Color(0xFF7B5A44),
    accent: Color(0xFFD96B27),
    accentActive: Color(0xFFB55419),
    onAccent: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFFFE3B8),
    borderColor: Color(0xFF2B1B12),
    borderWidth: 1.8,
    cardRadius: 20.0,
    cardElevation: 3.0,
    shadowColor: Color(0x2E2B1B12),
  );

  static const matcha = TeaThemeTokens(
    mood: TeaThemeMood.matcha,
    brightness: Brightness.light,
    canvas: Color(0xFFF2EDE4),
    surface: Color(0xFFFAF7F0),
    surfaceAlt: Color(0xFFE6DFD2),
    navBg: Color(0xFFEAE3D5),
    ink: Color(0xFF2A2B26),
    muted: Color(0xFF6D6B60),
    accent: Color(0xFF4F6D4A),
    accentActive: Color(0xFF3C5438),
    onAccent: Color(0xFFFAF7F0),
    accentSoft: Color(0xFFDCE5D7),
    borderColor: Color(0x384F6D4A),
    borderWidth: 1.0,
    cardRadius: 16.0,
    cardElevation: 1.5,
    shadowColor: Color(0x142A2B26),
  );

  static const roastedPuer = TeaThemeTokens(
    mood: TeaThemeMood.roastedPuer,
    brightness: Brightness.dark,
    canvas: Color(0xFF191310),
    surface: Color(0xFF261E1A),
    surfaceAlt: Color(0xFF332822),
    navBg: Color(0xFF221A16),
    ink: Color(0xFFF7EFE2),
    muted: Color(0xFFB5A193),
    accent: Color(0xFFE3B06B),
    accentActive: Color(0xFFC9944F),
    onAccent: Color(0xFF1D1410),
    accentSoft: Color(0xFF3B2D25),
    borderColor: Color(0x30E3B06B),
    borderWidth: 1.0,
    cardRadius: 22.0,
    cardElevation: 4.0,
    shadowColor: Color(0x66000000),
  );

  static TeaThemeTokens forMood(TeaThemeMood mood) {
    switch (mood) {
      case TeaThemeMood.milkTea:
        return milkTea;
      case TeaThemeMood.whiteTea:
        return whiteTea;
      case TeaThemeMood.honeyOolong:
        return honeyOolong;
      case TeaThemeMood.matcha:
        return matcha;
      case TeaThemeMood.roastedPuer:
        return roastedPuer;
    }
  }

  static TeaThemeTokens of(BuildContext context) {
    return Theme.of(context).extension<TeaThemeTokens>() ?? milkTea;
  }

  @override
  TeaThemeTokens copyWith({
    TeaThemeMood? mood,
    Brightness? brightness,
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? navBg,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? accentActive,
    Color? onAccent,
    Color? accentSoft,
    Color? borderColor,
    double? borderWidth,
    double? cardRadius,
    double? cardElevation,
    Color? shadowColor,
  }) {
    return TeaThemeTokens(
      mood: mood ?? this.mood,
      brightness: brightness ?? this.brightness,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      navBg: navBg ?? this.navBg,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentActive: accentActive ?? this.accentActive,
      onAccent: onAccent ?? this.onAccent,
      accentSoft: accentSoft ?? this.accentSoft,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      cardRadius: cardRadius ?? this.cardRadius,
      cardElevation: cardElevation ?? this.cardElevation,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  TeaThemeTokens lerp(ThemeExtension<TeaThemeTokens>? other, double t) {
    if (other is! TeaThemeTokens) return this;
    return TeaThemeTokens(
      mood: t < 0.5 ? mood : other.mood,
      brightness: t < 0.5 ? brightness : other.brightness,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      navBg: Color.lerp(navBg, other.navBg, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentActive: Color.lerp(accentActive, other.accentActive, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      cardElevation: lerpDouble(cardElevation, other.cardElevation, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

/// Local device preferences for theme mood and chip color display.
class AppearanceController extends ChangeNotifier {
  AppearanceController({
    TeaThemeMood initialMood = TeaThemeMood.milkTea,
    bool initialShowChipColors = true,
  }) : _mood = initialMood,
       _showChipColors = initialShowChipColors;

  static const kMoodPrefKey = 'tea_ranker.theme_mood';
  static const kShowChipColorsPrefKey = 'tea_ranker.show_chip_colors';

  TeaThemeMood _mood;
  bool _showChipColors;

  TeaThemeMood get mood => _mood;
  bool get showChipColors => _showChipColors;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMood = TeaThemeMood.fromStorageKey(
        prefs.getString(kMoodPrefKey),
      );
      final savedColors = prefs.getBool(kShowChipColorsPrefKey) ?? true;
      if (savedMood != _mood || savedColors != _showChipColors) {
        _mood = savedMood;
        _showChipColors = savedColors;
        notifyListeners();
      }
    } catch (_) {
      // Ignore storage errors (e.g., unit tests without plugin bindings).
    }
  }

  Future<void> setMood(TeaThemeMood mood) async {
    if (_mood == mood) return;
    _mood = mood;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kMoodPrefKey, mood.storageKey);
    } catch (_) {
      // Keep in-memory choice if persistence is unavailable.
    }
  }

  Future<void> setShowChipColors(bool value) async {
    if (_showChipColors == value) return;
    _showChipColors = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kShowChipColorsPrefKey, value);
    } catch (_) {
      // Keep in-memory choice if persistence is unavailable.
    }
  }
}

class AppearanceScope extends InheritedNotifier<AppearanceController> {
  const AppearanceScope({
    super.key,
    required AppearanceController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppearanceController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppearanceScope>()
        ?.notifier;
  }

  static TeaThemeMood moodOf(BuildContext context) {
    return maybeOf(context)?.mood ?? TeaThemeMood.milkTea;
  }

  static bool showChipColorsOf(BuildContext context) {
    return maybeOf(context)?.showChipColors ?? true;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/tea_types.dart';
import 'package:tea_ranker/l10n/chrome.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/theme/topping_colors.dart';
import 'package:tea_ranker/widgets/appearance_settings_card.dart';
import 'package:tea_ranker/widgets/tea_type_chip.dart';
import 'package:tea_ranker/widgets/topping_chip.dart';

void main() {
  test('all 5 tea moods round-trip via storageKey with milkTea fallback', () {
    for (final mood in TeaThemeMood.values) {
      expect(TeaThemeMood.fromStorageKey(mood.storageKey), mood);
    }
    expect(TeaThemeMood.fromStorageKey(null), TeaThemeMood.milkTea);
    expect(TeaThemeMood.fromStorageKey('unknown'), TeaThemeMood.milkTea);
  });

  test('each tea mood lifts cards off the canvas and Roasted Puer is dark', () {
    for (final mood in TeaThemeMood.values) {
      final theme = buildTeaTheme(mood: mood);
      final tokens = theme.extension<TeaThemeTokens>();
      expect(tokens, isNotNull);
      expect(tokens!.mood, mood);
      expect(tokens.surface, isNot(tokens.canvas));
      expect(theme.scaffoldBackgroundColor, tokens.canvas);
    }
    expect(
      buildTeaTheme(mood: TeaThemeMood.roastedPuer).brightness,
      Brightness.dark,
    );
    expect(
      buildTeaTheme(mood: TeaThemeMood.milkTea).brightness,
      Brightness.light,
    );
  });

  testWidgets('AppearanceSettingsCard switches tea moods and chip color toggle',
      (tester) async {
    final controller = AppearanceController();
    await tester.pumpWidget(
      AppearanceScope(
        controller: controller,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => MaterialApp(
            theme: buildTeaTheme(mood: controller.mood),
            locale: const Locale('en'),
            localizationsDelegates: teaL10nDelegates,
            supportedLocales: teaL10nLocales,
            home: Scaffold(
              body: AppearanceSettingsCard(
                mood: controller.mood,
                showChipColors: controller.showChipColors,
                onMoodChanged: controller.setMood,
                onShowChipColorsChanged: controller.setShowChipColors,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Milk Tea'), findsOneWidget);
    expect(find.text('White Tea'), findsOneWidget);
    expect(find.text('Honey Oolong'), findsOneWidget);
    expect(find.text('Matcha'), findsOneWidget);
    expect(find.text('Roasted Pu’er'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('theme-mood-matcha')));
    await tester.pumpAndSettle();
    expect(controller.mood, TeaThemeMood.matcha);

    await tester.tap(find.byKey(const ValueKey('theme-mood-roasted_puer')));
    await tester.pumpAndSettle();
    expect(controller.mood, TeaThemeMood.roastedPuer);

    expect(controller.showChipColors, isTrue);
    await tester.tap(find.byKey(const ValueKey('show-chip-colors-switch')));
    await tester.pumpAndSettle();
    expect(controller.showChipColors, isFalse);
  });

  testWidgets('AppearanceSettingsCard localizes tea mood names in zh-Hant', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        locale: const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hant',
        ),
        localizationsDelegates: teaL10nDelegates,
        supportedLocales: teaL10nLocales,
        home: Scaffold(
          body: AppearanceSettingsCard(
            mood: TeaThemeMood.milkTea,
            showChipColors: true,
            onMoodChanged: (_) {},
            onShowChipColorsChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('奶茶'), findsOneWidget);
    expect(find.text('白茶'), findsOneWidget);
    expect(find.text('蜜香烏龍'), findsOneWidget);
    expect(find.text('抹茶'), findsOneWidget);
    expect(find.text('熟普洱'), findsOneWidget);
  });

  testWidgets('ToppingChip respects showChipColors and forceColor', (
    tester,
  ) async {
    final controller = AppearanceController(initialShowChipColors: false);
    const bobaHex = '#3E2723';
    final customFill = toppingFill(colorHex: bobaHex, intensity: 100);

    await tester.pumpWidget(
      AppearanceScope(
        controller: controller,
        child: MaterialApp(
          theme: buildTeaTheme(mood: TeaThemeMood.milkTea),
          home: const Scaffold(
            body: Column(
              children: [
                ToppingChip(
                  key: ValueKey('themed-chip'),
                  label: 'Boba',
                  colorHex: bobaHex,
                  intensity: 100,
                ),
                ToppingChip(
                  key: ValueKey('forced-chip'),
                  label: 'Boba Edit',
                  colorHex: bobaHex,
                  intensity: 100,
                  forceColor: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Color chipBg(Key key) {
      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(AnimatedContainer),
        ),
      );
      return (container.decoration! as ShapeDecoration).color!;
    }

    expect(chipBg(const ValueKey('themed-chip')), TeaThemeTokens.milkTea.surfaceAlt);
    expect(chipBg(const ValueKey('forced-chip')), customFill);
  });

  testWidgets('TeaTypePrimaryRow respects showChipColors off', (tester) async {
    final controller = AppearanceController(initialShowChipColors: false);
    final types = [
      TeaTypeRow(
        id: 't1',
        name: 'Black',
        userId: null,
        isPrimary: true,
        isUserAdded: false,
        colorHex: '#C87A5A',
      ),
      TeaTypeRow(
        id: 't2',
        name: 'Green',
        userId: null,
        isPrimary: true,
        isUserAdded: false,
        colorHex: '#8BC34A',
      ),
    ];

    await tester.pumpWidget(
      AppearanceScope(
        controller: controller,
        child: MaterialApp(
          theme: buildTeaTheme(mood: TeaThemeMood.matcha),
          home: Scaffold(
            body: TeaTypePrimaryRow(
              types: types,
              selectedId: 't1',
              onToggle: (_) {},
            ),
          ),
        ),
      ),
    );

    final materials = tester.widgetList<Material>(find.byType(Material)).toList();
    final colors = materials.map((m) => m.color).toList();
    expect(colors, contains(TeaThemeTokens.matcha.accent));
    expect(colors, contains(TeaThemeTokens.matcha.surfaceAlt));
  });
}

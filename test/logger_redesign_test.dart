import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/grading/grade.dart';
import 'package:tea_ranker/l10n/chrome.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/widgets/base_toggles.dart';
import 'package:tea_ranker/widgets/grade_picker.dart';
import 'package:tea_ranker/widgets/percent_slider.dart';

void main() {
  testWidgets('SubratingBlock is visible immediately with Optional cue', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(mood: TeaThemeMood.milkTea),
        locale: const Locale('en'),
        localizationsDelegates: teaL10nDelegates,
        supportedLocales: teaL10nLocales,
        home: Scaffold(
          body: SubratingBlock(
            tea: null,
            toppings: null,
            taste: LetterGrade.a,
            price: null,
            showToppings: true,
            onChanged: (_, _) {},
          ),
        ),
      ),
    );

    expect(find.text('Optional'), findsOneWidget);
    expect(find.text(kSubratingSkipHint), findsOneWidget);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Taste'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Toppings'), findsOneWidget);
  });

  testWidgets('PercentGradientSlider shows disabledValueText and trailing pill',
      (tester) async {
    var fixed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(mood: TeaThemeMood.roastedPuer),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => PercentGradientSlider(
              label: 'Sugar',
              value: 30,
              strongColor: AppColors.sugarRed,
              enabled: !fixed,
              disabledValueText: 'Fixed',
              onChanged: (_) {},
              trailing: TextButton(
                onPressed: () => setState(() => fixed = !fixed),
                child: const Text('Toggle Fixed'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('30%', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Toggle Fixed'));
    await tester.pump();
    expect(find.textContaining('Fixed', findRichText: true), findsWidgets);
  });

  testWidgets('BaseToggles adapts to showChipColors off', (tester) async {
    final controller = AppearanceController(initialShowChipColors: false);
    await tester.pumpWidget(
      AppearanceScope(
        controller: controller,
        child: MaterialApp(
          theme: buildTeaTheme(mood: TeaThemeMood.matcha),
          home: Scaffold(
            body: BaseToggles(
              milk: true,
              fruit: false,
              onMilk: (_) {},
              onFruit: (_) {},
            ),
          ),
        ),
      ),
    );

    final materials = tester.widgetList<Material>(find.byType(Material));
    final colors = materials.map((m) => m.color).toList();
    expect(colors, contains(TeaThemeTokens.matcha.accent));
    expect(colors, contains(TeaThemeTokens.matcha.surfaceAlt));
  });
}

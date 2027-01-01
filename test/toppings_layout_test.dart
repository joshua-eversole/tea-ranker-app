import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/models.dart';
import 'package:tea_ranker/data/toppings_layout.dart';
import 'package:tea_ranker/grading/grade.dart';
import 'package:tea_ranker/screens/map_screen.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/theme/topping_colors.dart';
import 'package:tea_ranker/widgets/grade_picker.dart';
import 'package:tea_ranker/widgets/logger_toppings_picker.dart';
import 'package:tea_ranker/widgets/new_catalog_dialogs.dart';
import 'package:tea_ranker/widgets/topping_chip.dart';

ToppingRow topping(
  String id,
  String name, {
  bool userAdded = true,
  String? hex,
}) {
  return ToppingRow(
    id: id,
    name: name,
    userId: 'u1',
    isUserAdded: userAdded,
    colorHex: hex,
  );
}

DrinkEntryRow drinkWith(List<ToppingRow> toppings, {DateTime? at}) {
  return DrinkEntryRow(
    id: 'd-${toppings.map((t) => t.id).join()}',
    userId: 'u1',
    shopId: 's1',
    teaName: 'Milk tea',
    drinkType: 'Milk-based',
    sugarLevel: 30,
    iceLevel: 50,
    price: 65,
    grade: 4,
    overallGrade: 'A',
    notes: null,
    loggedAt: at ?? DateTime(2026, 12, 8, 12),
    toppings: toppings,
  );
}

void main() {
  final joshua = [
    topping('1', 'Agar Jelly'),
    topping('2', 'Almond Jelly'),
    topping('3', 'Ayou Jelly'),
    topping('4', 'Boba', hex: '#3E2723'),
    topping('5', 'Coffee'),
    topping('6', 'Grape Foam'),
    topping('7', 'Honeycomb Coffee Mochi'),
    topping('8', 'Pear Chunks'),
    topping('9', 'Pineapple Chunks'),
    topping('10', 'Sesame Milk'),
    topping('11', 'Tea Jelly'),
  ];

  test('default top-row constants are the five core toppings without Other', () {
    expect(newUserToppingSeeds, [
      'Boba',
      'Grass Jelly',
      'Coconut Jelly',
      'Cheese Foam',
      'Aloe',
    ]);
    expect(loggerPopularToppingNames, newUserToppingSeeds);
    expect(loggerPopularToppingNames, isNot(contains(kOtherToppingName)));
  });

  test('popularToppingsPresent returns only the five defaults in order', () {
    final present = popularToppingsPresent(joshua);
    expect(present.map((t) => t.name), ['Boba']);
  });

  test('Other moves below the divider with extras', () {
    final catalog = [
      ...joshua,
      topping('12', 'Other', userAdded: false, hex: kOtherToppingHex),
    ];
    expect(popularToppingsPresent(catalog).map((t) => t.name), ['Boba']);
    expect(
      extraToppingsRanked(
        catalog: catalog,
        joinCounts: const {},
      ).map((t) => t.name),
      contains('Other'),
    );
  });

  test('Boba is not an extra even when is_user_added', () {
    expect(isLoggerExtraTopping(joshua[3]), isFalse);
    expect(
      extraToppingsRanked(
        catalog: joshua,
        joinCounts: const {},
      ).map((t) => t.name),
      isNot(contains('Boba')),
    );
    expect(
      extraToppingsRanked(catalog: joshua, joinCounts: const {}).length,
      10,
    );
  });

  test('extras rank by most recently used first, then join count, then name', () {
    final coffee = joshua[4];
    final agar = joshua[0];
    final almond = joshua[1];
    final ranked = extraToppingsRanked(
      catalog: [agar, almond, coffee],
      lastUsedAt: {
        almond.id: DateTime(2026, 12, 10, 15),
        coffee.id: DateTime(2026, 12, 9, 12),
      },
      joinCounts: {coffee.id: 5, agar.id: 3, almond.id: 1},
    );
    expect(ranked.map((t) => t.name), ['Almond Jelly', 'Coffee', 'Agar Jelly']);
  });

  test('toppingLastUsedAt records the latest loggedAt per topping', () {
    final boba = joshua[3];
    final coffee = joshua[4];
    final early = DateTime(2026, 12, 1, 10);
    final late = DateTime(2026, 12, 9, 18);
    expect(
      toppingLastUsedAt([
        drinkWith([boba, coffee], at: early),
        drinkWith([boba], at: late),
      ]),
      {boba.id: late, coffee.id: early},
    );
  });

  test('join counts tally drink_toppings uses', () {
    final boba = joshua[3];
    final coffee = joshua[4];
    expect(
      toppingJoinCounts([
        drinkWith([boba, coffee]),
        drinkWith([boba]),
      ]),
      {boba.id: 2, coffee.id: 1},
    );
  });

  test('persistable toppings rating is null when none selected', () {
    expect(
      persistableToppingsRating(
        hasSelectedToppings: false,
        rating: LetterGrade.a,
      ),
      isNull,
    );
    expect(
      persistableToppingsRating(
        hasSelectedToppings: true,
        rating: LetterGrade.b,
      ),
      LetterGrade.b,
    );
  });

  test('two-line pack omits overflow when extras fit two lines', () {
    final pack = packLoggerExtras(widths: const [40, 40, 40], maxWidth: 200);
    expect(pack.overflow, isFalse);
    expect(pack.visible, [0, 1, 2]);
  });

  test('two-line pack overflows when extras need more than two lines', () {
    final pack = packLoggerExtras(
      widths: List<double>.filled(12, 70),
      maxWidth: 200,
    );
    expect(pack.overflow, isTrue);
    expect(pack.line1, isNotEmpty);
    expect(pack.visible.length, lessThan(12));
  });

  testWidgets('Default toppings render on one single horizontal row above Divider; Other below', (
    tester,
  ) async {
    final catalog = [
      ...joshua,
      topping('12', 'Grass Jelly'),
      topping('13', 'Coconut Jelly'),
      topping('14', 'Cheese Foam'),
      topping('15', 'Aloe'),
      topping('16', 'Other', userAdded: false, hex: kOtherToppingHex),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: LoggerToppingsPicker(
              catalog: catalog,
              selectedIds: const {},
              lastUsedAt: {'16': DateTime(2026, 12, 12)},
              joinCounts: const {},
              onToggle: (_) {},
              onAddNew: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('logger-default-toppings-row')), findsOneWidget);
    expect(find.text('Boba'), findsOneWidget);
    expect(find.text('Grass Jelly'), findsOneWidget);
    expect(find.text('Coconut Jelly'), findsOneWidget);
    expect(find.text('Cheese Foam'), findsOneWidget);
    expect(find.text('Aloe'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    expect(find.text(kAddNewChipLabel), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);

    final dividerY = tester.getCenter(find.byType(Divider)).dy;
    expect(tester.getCenter(find.text('Boba')).dy, lessThan(dividerY));
    expect(tester.getCenter(find.text('Grass Jelly')).dy, lessThan(dividerY));
    expect(tester.getCenter(find.text('Other')).dy, greaterThan(dividerY));
  });

  testWidgets('tapping Other selects it; Show more expands extras', (
    tester,
  ) async {
    final other = topping(
      '12',
      'Other',
      userAdded: false,
      hex: kOtherToppingHex,
    );
    final extras = [for (var i = 0; i < 8; i++) topping('e$i', 'Extra $i')];
    final selected = <String>{};
    var addTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: 280,
                    child: LoggerToppingsPicker(
                      catalog: [joshua[3], other, ...extras],
                      selectedIds: selected,
                      lastUsedAt: {'12': DateTime(2026, 12, 12)},
                      joinCounts: const {},
                      onToggle: (t) => setState(() {
                        if (selected.contains(t.id)) {
                          selected.remove(t.id);
                        } else {
                          selected.add(t.id);
                        }
                      }),
                      onAddNew: () => addTapped = true,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Other'));
    await tester.pump();
    expect(selected, {'12'});

    expect(find.text('Extra 7'), findsNothing);
    expect(find.text(kShowMoreChipLabel), findsOneWidget);

    await tester.tap(find.text(kAddNewChipLabel));
    expect(addTapped, isTrue);

    final showMoreY = tester.getCenter(find.text(kShowMoreChipLabel)).dy;
    final addNewY = tester.getCenter(find.text(kAddNewChipLabel)).dy;
    expect(showMoreY, closeTo(addNewY, 2));
    final extra0Y = tester.getCenter(find.text('Extra 0')).dy;
    expect(extra0Y, lessThan(showMoreY - 8));

    final showMoreChip = tester.widget<ToppingChip>(
      find.ancestor(
        of: find.text(kShowMoreChipLabel),
        matching: find.byType(ToppingChip),
      ),
    );
    final addNewChip = tester.widget<ToppingChip>(
      find.ancestor(
        of: find.text(kAddNewChipLabel),
        matching: find.byType(ToppingChip),
      ),
    );
    expect(showMoreChip.addNew, isTrue);
    expect(addNewChip.addNew, isTrue);
    expect(showMoreChip.colorHex, kAddNewChipHex);
    expect(addNewChip.colorHex, kAddNewChipHex);

    await tester.tap(find.text(kShowMoreChipLabel));
    await tester.pump();
    expect(find.text('Extra 7'), findsOneWidget);
    expect(find.text(kShowMoreChipLabel), findsNothing);
    expect(find.text(kShowLessChipLabel), findsOneWidget);

    final showLessY = tester.getCenter(find.text(kShowLessChipLabel)).dy;
    expect(
      showLessY,
      closeTo(tester.getCenter(find.text(kAddNewChipLabel)).dy, 2),
    );

    await tester.tap(find.text(kShowLessChipLabel));
    await tester.pump();
    expect(find.text('Extra 7'), findsNothing);
    expect(find.text(kShowMoreChipLabel), findsOneWidget);
    expect(find.text(kShowLessChipLabel), findsNothing);
  });

  testWidgets('Show more is omitted when extras fit two lines', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: LoggerToppingsPicker(
              catalog: [
                topping('4', 'Boba'),
                topping('e1', 'Agar Jelly'),
                topping('e2', 'Coffee'),
              ],
              selectedIds: const {},
              joinCounts: const {},
              onToggle: (_) {},
              onAddNew: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text(kShowMoreChipLabel), findsNothing);
    expect(find.text(kShowLessChipLabel), findsNothing);
    expect(find.text(kAddNewChipLabel), findsOneWidget);
    expect(find.text('Agar Jelly'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
  });

  testWidgets('Toppings grade hides until a topping is selected', (
    tester,
  ) async {
    var selected = false;
    LetterGrade? toppingsGrade;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  ToppingChip.fromRow(
                    topping('12', 'Other', userAdded: false),
                    selected: selected,
                    onTap: () => setState(() => selected = !selected),
                  ),
                  SubratingBlock(
                    tea: null,
                    toppings: toppingsGrade,
                    taste: null,
                    price: null,
                    showToppings: selected,
                    onChanged: (kind, value) {
                      if (kind == SubratingKind.toppings) {
                        setState(() => toppingsGrade = value);
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Taste'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Toppings'), findsNothing);

    await tester.tap(find.text('Other'));
    await tester.pump();
    expect(find.text('Toppings'), findsOneWidget);
  });

  testWidgets('Map stays brewing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapScreen()));
    expect(find.text('Map is brewing.'), findsOneWidget);
    expect(
      find.textContaining('Shop pins on a real map are next'),
      findsOneWidget,
    );
  });
}

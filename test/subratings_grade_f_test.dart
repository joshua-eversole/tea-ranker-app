import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/models.dart';
import 'package:tea_ranker/data/taste_stats.dart';
import 'package:tea_ranker/data/tea_repository.dart';
import 'package:tea_ranker/grading/grade.dart';
import 'package:tea_ranker/screens/drink_logger_screen.dart';
import 'package:tea_ranker/screens/map_screen.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/widgets/grade_circle.dart';
import 'package:tea_ranker/widgets/grade_picker.dart';

DrinkEntryRow drink({
  required String id,
  required String shopId,
  required DateTime at,
  int? grade = 4,
  String? overall,
  int? ratingTea,
  int? ratingToppings,
  ShopRow? shop,
}) {
  return DrinkEntryRow(
    id: id,
    userId: 'u1',
    shopId: shopId,
    teaName: 'Milk tea',
    drinkType: 'Milk-based',
    sugarLevel: 30,
    iceLevel: 50,
    price: 65,
    grade: grade,
    overallGrade: overall ?? LetterGrade.fromPoints(grade ?? 4)?.letter,
    notes: null,
    loggedAt: at,
    shop: shop,
    ratingTea: ratingTea,
    ratingToppings: ratingToppings,
  );
}

void main() {
  test('write payload stores F as 0 and skipped subratings as null', () {
    final payload = drinkEntryWritePayload(
      shopId: 'shop-1',
      teaName: 'Oolong',
      drinkType: 'Tea-based',
      sugarLevel: 30,
      iceLevel: 50,
      price: 65,
      grade: LetterGrade.f,
      notes: null,
      localDay: DateTime(2026, 12, 7),
    );
    expect(payload['grade'], 0);
    expect(payload['overall_grade'], 'F');
    expect(payload['rating_tea'], isNull);
    expect(payload['rating_toppings'], isNull);
    expect(payload['rating_taste'], isNull);
    expect(payload['rating_price'], isNull);
  });

  test('write payload keeps overall independent of subratings', () {
    final payload = drinkEntryWritePayload(
      shopId: 'shop-1',
      teaName: 'Oolong',
      drinkType: 'Tea-based',
      sugarLevel: 50,
      iceLevel: 50,
      price: 70,
      grade: LetterGrade.s,
      ratingTea: LetterGrade.f,
      ratingToppings: LetterGrade.d,
      ratingTaste: LetterGrade.a,
      ratingPrice: LetterGrade.b,
      notes: null,
      localDay: DateTime(2026, 12, 7),
    );
    expect(payload['grade'], 5);
    expect(payload['overall_grade'], 'S');
    expect(payload['rating_tea'], 0);
    expect(payload['rating_toppings'], 1);
    expect(payload['rating_taste'], 4);
    expect(payload['rating_price'], 3);
  });

  test('fromMap reads F and nullable subratings without coercing skip to F', () {
    final row = DrinkEntryRow.fromMap({
      'id': 'd',
      'user_id': 'u',
      'shop_id': 's',
      'tea_name': 'Special',
      'drink_type': 'Tea-based',
      'sugar_level': 50,
      'ice_level': 50,
      'price': 70,
      'grade': 0,
      'overall_grade': 'F',
      'rating_tea': 5,
      'rating_toppings': null,
      'rating_taste': 0,
      'notes': null,
      'logged_at': DateTime(2026, 12, 7, 12).toUtc().toIso8601String(),
    });
    expect(row.letter, LetterGrade.f);
    expect(row.teaRating, LetterGrade.s);
    expect(row.toppingsRating, isNull);
    expect(row.tasteRating, LetterGrade.f);
    expect(row.priceRating, isNull);
  });

  test('Save still requires overall, not subratings', () {
    expect(
      loggerCanSave(
        shop: '50 Lan',
        tea: 'Milk tea',
        priceText: '65',
        grade: LetterGrade.f,
        sugarFixed: true,
        iceFixed: true,
        sugar: 50,
        ice: 50,
        saving: false,
      ),
      isTrue,
    );
    expect(
      loggerCanSave(
        shop: '50 Lan',
        tea: 'Milk tea',
        priceText: '65',
        grade: null,
        sugarFixed: true,
        iceFixed: true,
        sugar: 50,
        ice: 50,
        saving: false,
      ),
      isFalse,
    );
  });

  test('shop avg treats F as 0 and does not crash', () {
    final shop = ShopRow(
      id: 's1',
      name: '50 Lan',
      userId: 'u1',
      isUserAdded: false,
    );
    final day = DateTime(2026, 12, 1, 12);
    final profile = buildTasteProfile(
      [
        drink(id: 'a', shopId: 's1', at: day, grade: 0, overall: 'F', shop: shop),
        drink(id: 'b', shopId: 's1', at: day, grade: 4, overall: 'A', shop: shop),
      ],
      [shop],
    );
    expect(profile.shopFeed, hasLength(1));
    expect(profile.shopFeed.first.averageGrade, 2.0);
    expect(profile.shopFeed.first.band, AggregateBand.c);
  });

  test('all-F shop aggregate is F, not a crash or D', () {
    final shop = ShopRow(
      id: 's1',
      name: '50 Lan',
      userId: 'u1',
      isUserAdded: false,
    );
    final profile = buildTasteProfile(
      [
        drink(
          id: 'a',
          shopId: 's1',
          at: DateTime(2026, 12, 1),
          grade: 0,
          shop: shop,
        ),
      ],
      [shop],
    );
    expect(profile.shopFeed.first.averageGrade, 0);
    expect(profile.shopFeed.first.band, AggregateBand.f);
  });

  testWidgets('overall segments include F; subrating tap again skips', (
    tester,
  ) async {
    LetterGrade? overall = LetterGrade.a;
    LetterGrade? tea;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  GradeSegments(
                    selected: overall,
                    onPick: (g) => setState(() => overall = g),
                  ),
                  SubratingBlock(
                    tea: tea,
                    toppings: null,
                    taste: null,
                    price: null,
                    showToppings: true,
                    onChanged: (kind, value) {
                      if (kind == SubratingKind.tea) {
                        setState(() => tea = value);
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

    expect(find.text('S'), findsWidgets);
    expect(find.text('F'), findsWidgets);
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Taste'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Toppings'), findsOneWidget);
    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SubratingBlock),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .whereType<String>()
        .where(
          (s) =>
              s == 'Tea' || s == 'Taste' || s == 'Price' || s == 'Toppings',
        )
        .toList();
    expect(labels, ['Tea', 'Taste', 'Price', 'Toppings']);
    expect(find.text(kSubratingSkipHint), findsOneWidget);

    await tester.tap(find.text('F').first);
    await tester.pump();
    expect(overall, LetterGrade.f);

    final teaChips = find.descendant(
      of: find.byType(CompactGradeChips).first,
      matching: find.text('A'),
    );
    await tester.tap(teaChips);
    await tester.pump();
    expect(tea, LetterGrade.a);
    await tester.tap(teaChips);
    await tester.pump();
    expect(tea, isNull);
  });

  testWidgets('GradeCircle paints F without crashing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GradeCircle(mark: 'F', size: 48)),
      ),
    );
    expect(find.text('F'), findsOneWidget);
    final container = tester.widget<Container>(
      find.descendant(
        of: find.byType(GradeCircle),
        matching: find.byType(Container),
      ),
    );
    final deco = container.decoration as BoxDecoration;
    expect(deco.color, AppColors.gradeF);
  });

  testWidgets('Toppings row is hidden when showToppings is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: SubratingBlock(
            tea: null,
            toppings: LetterGrade.a,
            taste: null,
            price: null,
            showToppings: false,
            onChanged: (_, __) {},
          ),
        ),
      ),
    );
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('Taste'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('Toppings'), findsNothing);
  });

  test('persistable toppings rating drops leftover letters', () {
    expect(
      persistableToppingsRating(
        hasSelectedToppings: false,
        rating: LetterGrade.s,
      ),
      isNull,
    );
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

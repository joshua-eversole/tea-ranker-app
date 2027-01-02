import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/models.dart';
import 'package:tea_ranker/data/shop_brands.dart';
import 'package:tea_ranker/grading/grade.dart';
import 'package:tea_ranker/screens/home_screen.dart';
import 'package:tea_ranker/screens/map_screen.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/widgets/grade_circle.dart';
import 'package:tea_ranker/widgets/home_shop_feed.dart';
import 'package:tea_ranker/widgets/shop_logo_circle.dart';
import 'package:tea_ranker/widgets/shop_name_text.dart';

ShopFeedItem feedItem({
  String name = 'Kebuke',
  String? nameZh = '可不可',
  int visits = 3,
  double average = 4.2,
}) {
  return ShopFeedItem(
    shop: ShopRow(
      id: 's1',
      name: name,
      nameZh: nameZh,
      userId: 'u1',
      isUserAdded: false,
    ),
    visitCount: visits,
    averageGrade: average,
    lastLoggedAt: DateTime(2026, 12, 8, 12),
  );
}

void main() {
  test('ProfileRow home_feed_layout defaults to list and reads grid', () {
    expect(
      ProfileRow.fromMap({'id': 'u', 'username': 'j'}).homeFeedLayout,
      HomeFeedLayout.list,
    );
    expect(
      ProfileRow.fromMap({
        'id': 'u',
        'username': 'j',
        'home_feed_layout': 'grid',
      }).homeFeedLayout,
      HomeFeedLayout.grid,
    );
    expect(
      ProfileRow.fromMap({
        'id': 'u',
        'username': 'j',
        'home_feed_layout': 'nope',
      }).homeFeedLayout,
      HomeFeedLayout.list,
    );
    expect(
      ProfileRow(
        id: 'u',
        username: 'j',
      ).copyWith(homeFeedLayout: HomeFeedLayout.grid).homeFeedLayout,
      HomeFeedLayout.grid,
    );
    expect(HomeFeedLayout.grid.columnValue, 'grid');
  });

  testWidgets('grid tile is logo + visits + grade, no shop name', (
    tester,
  ) async {
    var tapped = false;
    final item = feedItem();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 180,
              child: HomeShopGridTile(item: item, onTap: () => tapped = true),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(ShopNameText), findsNothing);
    expect(find.text('Kebuke / 可不可'), findsNothing);
    expect(find.text('3 visits'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.byType(ShopLogoCircle), findsOneWidget);
    expect(find.byType(GradeOrDash), findsOneWidget);

    final disc = tester.widget<SizedBox>(
      find.byKey(const ValueKey('shopLogoDisc')),
    );
    expect(disc.width, kHomeGridLogoSize);
    expect(disc.height, kHomeGridLogoSize);

    await tester.tap(find.byType(HomeShopGridTile));
    expect(tapped, isTrue);
  });

  testWidgets('grid tile shows 1 visit singular and cover-crops logos', (
    tester,
  ) async {
    final item = feedItem(visits: 1, average: 5);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: HomeShopGridTile(
            item: item,
            logoUrl: 'https://example.com/logo.png',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('1 visit'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
    expect(image.alignment, Alignment.center);
    expect(image.width, kHomeGridLogoSize);
    expect(image.height, kHomeGridLogoSize);
  });

  testWidgets('layout toggle switches list and grid', (tester) async {
    var layout = HomeFeedLayout.list;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return HomeFeedLayoutToggle(
                layout: layout,
                onChanged: (next) => setState(() => layout = next),
              );
            },
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('home-feed-list')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-feed-grid')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-feed-grid')));
    await tester.pump();
    expect(layout, HomeFeedLayout.grid);

    await tester.tap(find.byKey(const ValueKey('home-feed-list')));
    await tester.pump();
    expect(layout, HomeFeedLayout.list);
  });

  testWidgets('empty and error Home copy is unchanged', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTeaTheme(),
        home: HomeLoadError(onRetry: () {}),
      ),
    );
    expect(find.text('Couldn’t load your log.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-feed-grid')), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: HomeLoadSkeleton(
          welcome: 'Welcome back',
          loadingCopy: kHomeLoadingCopy,
        ),
      ),
    );
    expect(find.text(kHomeLoadingCopy), findsOneWidget);
    expect(find.text('No drinks yet.'), findsNothing);
    expect(find.byKey(const ValueKey('home-feed-grid')), findsNothing);
  });

  testWidgets('Map stays brewing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MapScreen()));
    expect(find.text('Map is brewing.'), findsOneWidget);
    expect(
      find.textContaining('Shop pins on a real map are next'),
      findsOneWidget,
    );
  });

  test('sortHomeShopFeed orders by recent, topRated, and mostVisited', () {
    final a = ShopFeedItem(
      shop: const ShopRow(id: 'a', name: 'A', userId: 'u', isUserAdded: false),
      visitCount: 2,
      averageGrade: 5.0,
      lastLoggedAt: DateTime(2026, 12, 1),
    );
    final b = ShopFeedItem(
      shop: const ShopRow(id: 'b', name: 'B', userId: 'u', isUserAdded: false),
      visitCount: 10,
      averageGrade: 3.5,
      lastLoggedAt: DateTime(2026, 12, 5),
    );
    final c = ShopFeedItem(
      shop: const ShopRow(id: 'c', name: 'C', userId: 'u', isUserAdded: false),
      visitCount: 4,
      averageGrade: 4.2,
      lastLoggedAt: DateTime(2026, 12, 10),
    );

    expect(
      sortHomeShopFeed([a, b, c], HomeShopSort.recent).map((e) => e.shop.id),
      ['c', 'b', 'a'],
    );
    expect(
      sortHomeShopFeed([a, b, c], HomeShopSort.topRated).map((e) => e.shop.id),
      ['a', 'c', 'b'],
    );
    expect(
      sortHomeShopFeed(
        [a, b, c],
        HomeShopSort.mostVisited,
      ).map((e) => e.shop.id),
      ['b', 'c', 'a'],
    );
  });

  test('overallAverageBand computes diary average band and handles empty', () {
    expect(overallAverageBand(const []), isNull);
    final entries = [
      DrinkEntryRow(
        id: '1',
        userId: 'u',
        shopId: 's',
        teaName: 'Tea',
        drinkType: 'Tea-based',
        sugarLevel: 30,
        iceLevel: 30,
        price: 50,
        grade: 5,
        overallGrade: 'S',
        notes: null,
        loggedAt: DateTime(2026, 12, 1),
      ),
      DrinkEntryRow(
        id: '2',
        userId: 'u',
        shopId: 's',
        teaName: 'Milk Tea',
        drinkType: 'Milk-based',
        sugarLevel: 30,
        iceLevel: 30,
        price: 60,
        grade: 4,
        overallGrade: 'A',
        notes: null,
        loggedAt: DateTime(2026, 12, 2),
      ),
    ];
    expect(overallAverageBand(entries), AggregateBand.aPlus);
  });
}

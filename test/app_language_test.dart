import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/models.dart';
import 'package:tea_ranker/data/shop_search.dart';
import 'package:tea_ranker/l10n/chrome.dart';
import 'package:tea_ranker/screens/map_screen.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/widgets/app_language_control.dart';
import 'package:tea_ranker/widgets/friend_card.dart';
import 'package:tea_ranker/data/social.dart';
import 'package:tea_ranker/widgets/shop_name_text.dart';
import 'package:tea_ranker/widgets/tea_nav_bar.dart';

ShopRow shop({String? name = '50 Lan', String? nameZh = '五十嵐'}) {
  return ShopRow(
    id: 's1',
    name: name,
    nameZh: nameZh,
    userId: 'u',
    isUserAdded: true,
  );
}

Widget wrapChrome(Widget child, {AppLanguage language = AppLanguage.mix}) {
  return AppLanguageScope(
    language: language,
    child: MaterialApp(
      theme: buildTeaTheme(),
      locale: language.materialLocale,
      localizationsDelegates: teaL10nDelegates,
      supportedLocales: teaL10nLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  test('app_language defaults to mix and reads en/zh', () {
    expect(
      ProfileRow.fromMap({'id': 'u', 'username': 'j'}).appLanguage,
      AppLanguage.mix,
    );
    expect(
      ProfileRow.fromMap({
        'id': 'u',
        'username': 'j',
        'app_language': 'en',
      }).appLanguage,
      AppLanguage.en,
    );
    expect(
      ProfileRow.fromMap({
        'id': 'u',
        'username': 'j',
        'app_language': 'zh',
      }).appLanguage,
      AppLanguage.zh,
    );
    expect(
      ProfileRow.fromMap({
        'id': 'u',
        'username': 'j',
        'app_language': 'nope',
      }).appLanguage,
      AppLanguage.mix,
    );
    expect(AppLanguage.mix.columnValue, 'mix');
    expect(AppLanguage.zh.materialLocale.scriptCode, 'Hant');
    expect(AppLanguage.en.materialLocale.languageCode, 'en');
    expect(AppLanguage.mix.materialLocale.languageCode, 'en');
  });

  test('shop line name follows language with fallback', () {
    final both = shop();
    expect(shopLineName(both, AppLanguage.mix), '50 Lan / 五十嵐');
    expect(shopLineName(both, AppLanguage.en), '50 Lan');
    expect(shopLineName(both, AppLanguage.zh), '五十嵐');

    final enOnly = shop(nameZh: null);
    expect(shopLineName(enOnly, AppLanguage.zh), '50 Lan');
    expect(shopLineName(enOnly, AppLanguage.en), '50 Lan');
    expect(shopLineName(enOnly, AppLanguage.mix), '50 Lan');

    final zhOnly = shop(name: null);
    expect(shopLineName(zhOnly, AppLanguage.en), '五十嵐');
    expect(shopLineName(zhOnly, AppLanguage.zh), '五十嵐');
    expect(shopLineName(zhOnly, AppLanguage.mix), '五十嵐');
  });

  test('autocomplete still matches either name', () {
    final both = shop();
    expect(both.matchesNeedle('50 lan'), isTrue);
    expect(both.matchesNeedle('五十嵐'), isTrue);
    expect(both.matchesNeedle('50 Lan / 五十嵐'), isTrue);
    expect(matchingShops([both], '五十').map((s) => s.id), ['s1']);
    expect(matchingShops([both], 'lan').map((s) => s.id), ['s1']);
  });

  testWidgets('ShopNameText mix shows both names', (tester) async {
    await tester.pumpWidget(
      wrapChrome(ShopNameText(shop: shop()), language: AppLanguage.mix),
    );
    expect(find.text('50 Lan / 五十嵐'), findsOneWidget);
    expect(find.text('50 Lan'), findsNothing);
  });

  testWidgets('ShopNameText en uses English only', (tester) async {
    await tester.pumpWidget(
      wrapChrome(ShopNameText(shop: shop()), language: AppLanguage.en),
    );
    expect(find.text('50 Lan'), findsOneWidget);
    expect(find.text('50 Lan / 五十嵐'), findsNothing);
  });

  testWidgets('ShopNameText zh uses Chinese only', (tester) async {
    await tester.pumpWidget(
      wrapChrome(ShopNameText(shop: shop()), language: AppLanguage.zh),
    );
    expect(find.text('五十嵐'), findsOneWidget);
    expect(find.text('50 Lan / 五十嵐'), findsNothing);
  });

  testWidgets(
    'Map brewing copy is English in mix and Traditional Chinese in zh',
    (tester) async {
      await tester.pumpWidget(wrapChrome(const MapScreen()));
      expect(find.text('Map is brewing.'), findsOneWidget);
      expect(
        find.textContaining('Shop pins on a real map are next'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        wrapChrome(const MapScreen(), language: AppLanguage.zh),
      );
      expect(find.text('地圖醞釀中。'), findsOneWidget);
      expect(find.text('Map is brewing.'), findsNothing);
      expect(find.textContaining('店家地圖標記即將推出'), findsOneWidget);
    },
  );

  testWidgets('nav chrome is Traditional Chinese when language is zh', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapChrome(
        SizedBox(
          width: 360,
          height: 52,
          child: TeaNavBar(selectedIndex: 0, onSelect: (_) {}),
        ),
        language: AppLanguage.zh,
      ),
    );
    expect(find.text('首頁'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('Profile language control has English / 繁體中文 / Mix', (
    tester,
  ) async {
    var language = AppLanguage.mix;
    await tester.pumpWidget(
      wrapChrome(
        StatefulBuilder(
          builder: (context, setState) {
            return AppLanguageControl(
              value: language,
              onChanged: (next) => setState(() => language = next),
            );
          },
        ),
      ),
    );
    expect(find.text('English'), findsOneWidget);
    expect(find.text('繁體中文'), findsOneWidget);
    expect(find.text('Mix'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('app-language-zh')));
    await tester.pump();
    expect(language, AppLanguage.zh);
    await tester.tap(find.byKey(const ValueKey('app-language-en')));
    await tester.pump();
    expect(language, AppLanguage.en);
  });

  testWidgets('friend cards still render under zh chrome', (tester) async {
    await tester.pumpWidget(
      wrapChrome(
        FriendCard(
          friend: const DirectoryProfile(
            id: 'f1',
            username: 'mei',
            favoriteDrink: '珍珠奶茶',
          ),
          drinkCount: 3,
        ),
        language: AppLanguage.zh,
      ),
    );
    expect(find.text('mei'), findsOneWidget);
    expect(find.text('3 杯紀錄'), findsOneWidget);
    expect(find.text('3 drinks logged'), findsNothing);
    expect(find.text('Favorite drink  珍珠奶茶'), findsNothing);
    expect(find.text('最愛飲料  珍珠奶茶'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tea_ranker/data/hangouts.dart';
import 'package:tea_ranker/data/models.dart';
import 'package:tea_ranker/data/social.dart';
import 'package:tea_ranker/l10n/chrome.dart';
import 'package:tea_ranker/screens/friend_taste_screen.dart';
import 'package:tea_ranker/screens/map_screen.dart';
import 'package:tea_ranker/screens/social_screen.dart';
import 'package:tea_ranker/theme/tokens.dart';
import 'package:tea_ranker/widgets/friend_card.dart';

ShopRow fiftyLan() => const ShopRow(
  id: 's1',
  name: '50 Lan',
  nameZh: '五十嵐',
  userId: 'u',
  isUserAdded: true,
);

DrinkEntryRow wintermelon() => DrinkEntryRow(
  id: 'd1',
  userId: 'you',
  shopId: 's1',
  teaName: 'Wintermelon',
  drinkType: 'Tea-based',
  sugarLevel: 30,
  iceLevel: 50,
  price: 50,
  grade: 5,
  overallGrade: 'S',
  notes: 'do not show',
  loggedAt: DateTime(2026, 10, 1, 12),
  shop: fiftyLan(),
);

HangoutInvite hangoutInvite() => HangoutInvite(
  companion: const DrinkCompanionRow(
    drinkEntryId: 'd1',
    friendUserId: 'me',
    inviteStatus: CompanionInviteStatus.pending,
  ),
  senderId: 'you',
  senderUsername: 'mei',
  shopName: '50 Lan / 五十嵐',
  localDay: DateTime(2026, 10, 21),
  shop: fiftyLan(),
);

Widget wrapChrome(Widget child, {AppLanguage language = AppLanguage.mix}) {
  return AppLanguageScope(
    language: language,
    child: MaterialApp(
      theme: buildTeaTheme(),
      locale: language.materialLocale,
      localizationsDelegates: teaL10nDelegates,
      supportedLocales: teaL10nLocales,
      home: Scaffold(backgroundColor: AppColors.cream, body: child),
    ),
  );
}

void main() {
  test('hangout invite shop line follows language; prefill stays mix', () {
    final invite = hangoutInvite();
    expect(invite.shopLine(AppLanguage.mix), '50 Lan / 五十嵐');
    expect(invite.shopLine(AppLanguage.en), '50 Lan');
    expect(invite.shopLine(AppLanguage.zh), '五十嵐');
    expect(invite.prefill.shopName, '50 Lan / 五十嵐');
  });

  testWidgets('Social chrome is Traditional Chinese in zh', (tester) async {
    await tester.pumpWidget(
      wrapChrome(const SizedBox.shrink(), language: AppLanguage.zh),
    );
    final l10n = AppLocalizations.of(tester.element(find.byType(SizedBox)))!;
    expect(l10n.socialTitle, '社交');
    expect(l10n.loadingFriends, '正在載入好友…');
    expect(l10n.loadSocialError, '無法載入社交。');
    expect(l10n.searchUsernames, '搜尋使用者名稱');
    expect(l10n.searchIdle, '輸入使用者名稱來找 Tea Ranker 上的人。');
    expect(l10n.searchEmpty, '沒有符合的使用者名稱。');
    expect(l10n.sendFriendRequest, '送出好友邀請');
    expect(l10n.requestSent, '已邀請');
    expect(l10n.alreadyFriends, '好友');
    expect(l10n.invitedYou, '邀請了你');
    expect(l10n.invitations, '邀請');
    expect(l10n.noInvitations, '目前沒有邀請。');
    expect(l10n.accept, '接受');
    expect(l10n.decline, '拒絕');
    expect(l10n.friendsTitle, '好友');
    expect(l10n.noFriends, '還沒有好友。搜尋使用者名稱來送出邀請。');
    expect(l10n.lastDrinks, '最近飲料');
    expect(l10n.loadingTheirLog, '正在載入他們的紀錄…');
    expect(l10n.loadFriendError, '無法載入這位好友的紀錄。');
    expect(l10n.hangoutInvitations, '揪團邀請');
    expect(l10n.loadingTheirDrink, '正在載入他們的飲料…');
    expect(l10n.tasteProfile, '口味檔案');
  });

  testWidgets('mix keeps English Social chrome', (tester) async {
    await tester.pumpWidget(wrapChrome(const SizedBox.shrink()));
    final l10n = AppLocalizations.of(tester.element(find.byType(SizedBox)))!;
    expect(l10n.socialTitle, kSocialTitle);
    expect(l10n.loadingFriends, kSocialLoadingCopy);
    expect(l10n.sendFriendRequest, kSendFriendRequestLabel);
    expect(l10n.hangoutInvitations, kHangoutInvitationsTitle);
  });

  testWidgets(
    'hangout invite tile shop name follows language; username stays',
    (tester) async {
      final invite = hangoutInvite();
      await tester.pumpWidget(
        wrapChrome(
          HangoutInviteTile(
            invite: invite,
            busy: false,
            onAccept: () {},
            onDecline: () {},
          ),
          language: AppLanguage.zh,
        ),
      );
      expect(find.text('mei'), findsOneWidget);
      expect(find.text('五十嵐'), findsOneWidget);
      expect(find.text('50 Lan / 五十嵐'), findsNothing);
      expect(find.text('接受'), findsOneWidget);
      expect(find.text('拒絕'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);

      await tester.pumpWidget(
        wrapChrome(
          HangoutInviteTile(
            invite: invite,
            busy: false,
            onAccept: () {},
            onDecline: () {},
          ),
          language: AppLanguage.en,
        ),
      );
      expect(find.text('50 Lan'), findsOneWidget);
      expect(find.text('五十嵐'), findsNothing);
      expect(find.text('Accept'), findsOneWidget);
    },
  );

  testWidgets('friend last-3 shop name follows language; drink name stays', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapChrome(
        FriendDrinkCard(drink: wintermelon()),
        language: AppLanguage.zh,
      ),
    );
    expect(find.text('Wintermelon'), findsOneWidget);
    expect(find.text('五十嵐'), findsOneWidget);
    expect(find.text('50 Lan / 五十嵐'), findsNothing);
    expect(find.text('do not show'), findsNothing);
  });

  testWidgets('friend card user content is not translated', (tester) async {
    await tester.pumpWidget(
      wrapChrome(
        const FriendCard(
          friend: DirectoryProfile(
            id: 'you',
            username: 'Mei Chen',
            favoriteDrink: 'Brown sugar boba',
          ),
          drinkCount: 1,
        ),
        language: AppLanguage.zh,
      ),
    );
    expect(find.text('Mei Chen'), findsOneWidget);
    expect(find.text('1 杯紀錄'), findsOneWidget);
    expect(find.text('1 drink logged'), findsNothing);
    expect(find.text('最愛飲料  Brown sugar boba'), findsOneWidget);
  });

  testWidgets('Map stays brewing in mix and zh', (tester) async {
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
  });
}

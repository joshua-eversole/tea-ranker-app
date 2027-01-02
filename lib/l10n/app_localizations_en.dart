// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tea Ranker';

  @override
  String get navHome => 'Home';

  @override
  String get navMap => 'Map';

  @override
  String get navSocial => 'Social';

  @override
  String get navProfile => 'Profile';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String welcomeBackName(String username) {
    return 'Welcome back, $username';
  }

  @override
  String get noDrinksYet => 'No drinks yet.';

  @override
  String get noDrinksYetShort => 'No drinks yet';

  @override
  String get logFirstDrink => 'Log your first drink';

  @override
  String get loadingLog => 'Loading your log…';

  @override
  String get loadLogError => 'Couldn’t load your log.';

  @override
  String get retry => 'Retry';

  @override
  String get shopsHeading => 'Shops';

  @override
  String visitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String get rowList => 'Row list';

  @override
  String get logoGrid => 'Logo grid';

  @override
  String get mapBrewing => 'Map is brewing.';

  @override
  String get mapBrewingSub =>
      'Shop pins on a real map are next — your log stays private until then.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get username => 'Username';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get favoriteDrink => 'Favorite drink';

  @override
  String get favoriteDrinkHint => 'Brown sugar boba';

  @override
  String get tasteProfile => 'Taste Profile';

  @override
  String get drinkDefaults => 'Drink defaults';

  @override
  String get drinkDefaultsHint =>
      'New logs start at these sugar and ice levels.';

  @override
  String get defaultSugar => 'Default sugar';

  @override
  String get defaultIce => 'Default ice';

  @override
  String get toppingColors => 'Topping colors';

  @override
  String get toppingColorsHint =>
      'Tap a chip to change its background. The same fill shows on the logger and visit cards.';

  @override
  String get noToppingsYet => 'No toppings yet. Add one when you log a drink.';

  @override
  String get teaTypeColors => 'Tea type colors';

  @override
  String get teaTypeColorsHint =>
      'Matcha, Hojicha, Pu’er, White, Jasmine, Tieguanyin, and extras. Tap a chip to change its fill. Black, Green, and Oolong stay the pastel tile colors.';

  @override
  String get noExtraTypes =>
      'No extra types yet. Add one when you log a drink.';

  @override
  String get signOut => 'Sign out';

  @override
  String get appFooter => 'Tea Ranker · PWA';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '繁體中文';

  @override
  String get languageMix => 'Mix';

  @override
  String get languageHint =>
      'English or 繁體中文 for the whole UI. Mix keeps English chrome and shows both shop names.';

  @override
  String get avgSugar => 'Avg sugar';

  @override
  String get favoriteBase => 'Favorite base';

  @override
  String get highestShop => 'Highest shop';

  @override
  String get highestType => 'Highest type';

  @override
  String get moreTasteDetails => 'More taste details';

  @override
  String get openTasteDetailsHint => 'Open for more information';

  @override
  String get tasteDetails => 'Taste details';

  @override
  String get close => 'Close';

  @override
  String get avgIce => 'Avg ice';

  @override
  String get mostVisitedShop => 'Most visited shop';

  @override
  String favoriteShopForBase(String base) {
    return 'Favorite $base shop';
  }

  @override
  String get teaTypeRankings => 'Tea type rankings';

  @override
  String get averagePrice => 'Average price';

  @override
  String get favoriteTopping => 'Favorite topping';

  @override
  String get daysSinceLastDrink => 'Days since last drink';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get milkBased => 'Milk-based';

  @override
  String get fruitBased => 'Fruit-based';

  @override
  String get teaBased => 'Tea-based';

  @override
  String get signInSubtitle => 'Sign in to your boba diary.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get needAccount => 'Need an account? Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get signupHint =>
      'Email confirmation is on — you’ll need to confirm before login.';

  @override
  String get signUp => 'Sign up';

  @override
  String get creating => 'Creating…';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get pickUsername => 'Pick a username.';

  @override
  String get confirmEmailNotice =>
      'Confirm your email before you sign in. Check your inbox for the link, then come back to log in.';

  @override
  String get confirmEmailBeforeSignIn =>
      'Confirm your email before signing in. Check your inbox for the link.';

  @override
  String get invalidCredentials =>
      'Those credentials don’t match. Check your email and password.';

  @override
  String get signInFailed => 'Couldn’t sign in. Try again.';

  @override
  String get signupFailed => 'Couldn’t create the account. Try again.';

  @override
  String get logDrink => 'Log a drink';

  @override
  String get editDrink => 'Edit drink';

  @override
  String get dateVisited => 'Date visited';

  @override
  String get shop => 'Shop';

  @override
  String get shopHint => 'English or 中文';

  @override
  String get createdByAnotherUser => 'Created by another user';

  @override
  String get drink => 'Drink';

  @override
  String get price => 'Price';

  @override
  String get teaType => 'Tea type';

  @override
  String get base => 'Base';

  @override
  String get sugar => 'Sugar';

  @override
  String get ice => 'Ice';

  @override
  String get toppings => 'Toppings';

  @override
  String get grade => 'Grade';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get withAnyone => 'With anyone?';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get fixed => 'Fixed';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get addNew => 'Add new +';

  @override
  String get newTeaType => 'New Tea Type';

  @override
  String get newTopping => 'New Topping';

  @override
  String get nameHint => 'Name';

  @override
  String get add => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String get visitMissing => 'That visit isn’t in your log.';

  @override
  String get milk => 'Milk';

  @override
  String get fruit => 'Fruit';

  @override
  String get tea => 'Tea';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Assam, Jasmine';

  @override
  String get subratingSkipHint => 'Optional. Tap a letter, tap again to skip.';

  @override
  String get subratingTea => 'Tea';

  @override
  String get subratingToppings => 'Toppings';

  @override
  String get subratingTaste => 'Taste';

  @override
  String get subratingPrice => 'Price';

  @override
  String get deleteVisit => 'Delete visit';

  @override
  String get deleteVisitConfirm => 'Are you sure you want to delete this?';

  @override
  String get delete => 'Delete';

  @override
  String get editShop => 'Edit shop';

  @override
  String get shopNotes => 'Shop notes';

  @override
  String get addShopNotes => 'Click here to add notes about this shop';

  @override
  String get englishName => 'English';

  @override
  String get chineseName => '中文';

  @override
  String get addOrReplaceLogo => 'Add or replace logo';

  @override
  String get pickMainColor => 'Pick the main color';

  @override
  String get tintHomeRow => 'Tint Home row';

  @override
  String get tintStrength => 'Tint strength';

  @override
  String get custom => 'Custom';

  @override
  String get customRgb => 'Custom RGB';

  @override
  String get hex => 'Hex';

  @override
  String get edit => 'Edit';

  @override
  String get withPrefix => 'With ';

  @override
  String teaTypeWith(String labeled) {
    return 'with $labeled';
  }

  @override
  String get brightDefaults => 'Bright defaults';

  @override
  String get intensity => 'Intensity';

  @override
  String get preview => 'Preview';

  @override
  String get saveDrinkFailed =>
      'Couldn’t save this drink. Check the form and try again.';

  @override
  String get addToppingFailed => 'Couldn’t add that topping.';

  @override
  String get saveTeaTypeFailed =>
      'Couldn’t save that tea type. Paste supabase/tea_types.sql first.';

  @override
  String get addTeaTypeFailed =>
      'Couldn’t add that tea type. Paste supabase/tea_types.sql first.';

  @override
  String get saveShopFailed =>
      'Couldn’t save shop settings. Paste supabase/shop_brands_and_logos.sql in the Supabase SQL editor.';

  @override
  String get saveNotesFailed =>
      'Couldn’t save shop notes. Paste supabase/zh_only_shops_and_profile_defaults.sql in the Supabase SQL editor.';

  @override
  String get deleteVisitFailed => 'Couldn’t delete that visit.';

  @override
  String get saveFavoriteFailed =>
      'Couldn’t save favorite drink. Paste supabase/profiles_favorite_drink.sql in the Supabase SQL editor.';

  @override
  String get saveDefaultsFailed =>
      'Couldn’t save defaults. Paste supabase/zh_only_shops_and_profile_defaults.sql in the Supabase SQL editor.';

  @override
  String get saveToppingColorFailed =>
      'Couldn’t save that color. Paste supabase/toppings_color_hex.sql and supabase/toppings_color_intensity.sql in the Supabase SQL editor.';

  @override
  String get saveTeaTypeColorFailed =>
      'Couldn’t save that color. Paste supabase/tea_types_color_hex.sql in the Supabase SQL editor.';

  @override
  String get saveLanguageFailed =>
      'Couldn’t save language. Paste supabase/profiles_app_language.sql in the Supabase SQL editor.';

  @override
  String get languageSqlHint =>
      'Paste supabase/profiles_app_language.sql in the Supabase SQL editor.';

  @override
  String get socialTitle => 'Social';

  @override
  String get loadingFriends => 'Loading friends…';

  @override
  String get loadSocialError => 'Couldn’t load Social.';

  @override
  String get searchUsernames => 'Search usernames';

  @override
  String get searchIdle => 'Type a username to find people on Tea Ranker.';

  @override
  String get searchEmpty => 'No usernames match.';

  @override
  String get sendFriendRequest => 'Send friend request';

  @override
  String get sendingRequest => 'Sending…';

  @override
  String get requestSent => 'Requested';

  @override
  String get alreadyFriends => 'Friends';

  @override
  String get invitedYou => 'Invited you';

  @override
  String get invitations => 'Invitations';

  @override
  String get noInvitations => 'No invitations right now.';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get noFriends =>
      'No friends yet. Search a username to send a request.';

  @override
  String get lastDrinks => 'Last drinks';

  @override
  String get loadingTheirLog => 'Loading their log…';

  @override
  String get loadFriendError => 'Couldn’t load this friend’s log.';

  @override
  String get hangoutInvitations => 'Hangout invitations';

  @override
  String get hangoutSheetDone => 'Done';

  @override
  String get loadingTheirDrink => 'Loading their drink…';

  @override
  String get loadHangoutDrinkError => 'Couldn’t load this drink.';

  @override
  String get someone => 'Someone';

  @override
  String get friendFallback => 'Friend';

  @override
  String get back => 'Back';

  @override
  String drinksLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drinks logged',
      one: '1 drink logged',
    );
    return '$_temp0';
  }

  @override
  String favoriteDrinkLine(String drink) {
    return 'Favorite drink  $drink';
  }

  @override
  String get sendRequestFailed =>
      'Couldn’t send that request. Paste supabase/friendships_status_and_rls.sql in the Supabase SQL editor.';

  @override
  String get acceptInviteFailed => 'Couldn’t accept that invitation.';

  @override
  String get declineInviteFailed => 'Couldn’t decline that invitation.';

  @override
  String get openHangoutFailed => 'Couldn’t open that hangout.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get teaThemeLabel => 'Tea theme';

  @override
  String get themeMilkTea => 'Milk Tea';

  @override
  String get themeWhiteTea => 'White Tea';

  @override
  String get themeHoneyOolong => 'Honey Oolong';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeRoastedPuer => 'Roasted Pu’er';

  @override
  String get showChipColorsTitle => 'Tea & topping colors';

  @override
  String get showChipColorsSubtitle =>
      'Show custom colors on tea types and toppings, or switch off for calm theme-matched chips.';

  @override
  String get loggerSectionOrder => 'The order';

  @override
  String get loggerSectionTeaBase => 'Tea & base';

  @override
  String get loggerSectionToppings => 'Toppings';

  @override
  String get loggerSectionVerdict => 'Verdict';

  @override
  String get optionalTag => 'Optional';

  @override
  String get today => 'Today';

  @override
  String get homeCupsLabel => 'Cups';

  @override
  String get homeShopsLabel => 'Shops';

  @override
  String get homeAvgGradeLabel => 'Avg grade';

  @override
  String get sortRecent => 'Recent';

  @override
  String get sortTopRated => 'Top rated';

  @override
  String get sortMostVisited => 'Most visited';
}

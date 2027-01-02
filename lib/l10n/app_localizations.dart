import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tea Ranker'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navMap;

  /// No description provided for @navSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get navSocial;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @welcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {username}'**
  String welcomeBackName(String username);

  /// No description provided for @noDrinksYet.
  ///
  /// In en, this message translates to:
  /// **'No drinks yet.'**
  String get noDrinksYet;

  /// No description provided for @noDrinksYetShort.
  ///
  /// In en, this message translates to:
  /// **'No drinks yet'**
  String get noDrinksYetShort;

  /// No description provided for @logFirstDrink.
  ///
  /// In en, this message translates to:
  /// **'Log your first drink'**
  String get logFirstDrink;

  /// No description provided for @loadingLog.
  ///
  /// In en, this message translates to:
  /// **'Loading your log…'**
  String get loadingLog;

  /// No description provided for @loadLogError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your log.'**
  String get loadLogError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @shopsHeading.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get shopsHeading;

  /// No description provided for @visitCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 visit} other{{count} visits}}'**
  String visitCount(int count);

  /// No description provided for @rowList.
  ///
  /// In en, this message translates to:
  /// **'Row list'**
  String get rowList;

  /// No description provided for @logoGrid.
  ///
  /// In en, this message translates to:
  /// **'Logo grid'**
  String get logoGrid;

  /// No description provided for @mapBrewing.
  ///
  /// In en, this message translates to:
  /// **'Map is brewing.'**
  String get mapBrewing;

  /// No description provided for @mapBrewingSub.
  ///
  /// In en, this message translates to:
  /// **'Shop pins on a real map are next — your log stays private until then.'**
  String get mapBrewingSub;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @favoriteDrink.
  ///
  /// In en, this message translates to:
  /// **'Favorite drink'**
  String get favoriteDrink;

  /// No description provided for @favoriteDrinkHint.
  ///
  /// In en, this message translates to:
  /// **'Brown sugar boba'**
  String get favoriteDrinkHint;

  /// No description provided for @tasteProfile.
  ///
  /// In en, this message translates to:
  /// **'Taste Profile'**
  String get tasteProfile;

  /// No description provided for @drinkDefaults.
  ///
  /// In en, this message translates to:
  /// **'Drink defaults'**
  String get drinkDefaults;

  /// No description provided for @drinkDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'New logs start at these sugar and ice levels.'**
  String get drinkDefaultsHint;

  /// No description provided for @defaultSugar.
  ///
  /// In en, this message translates to:
  /// **'Default sugar'**
  String get defaultSugar;

  /// No description provided for @defaultIce.
  ///
  /// In en, this message translates to:
  /// **'Default ice'**
  String get defaultIce;

  /// No description provided for @toppingColors.
  ///
  /// In en, this message translates to:
  /// **'Topping colors'**
  String get toppingColors;

  /// No description provided for @toppingColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a chip to change its background. The same fill shows on the logger and visit cards.'**
  String get toppingColorsHint;

  /// No description provided for @noToppingsYet.
  ///
  /// In en, this message translates to:
  /// **'No toppings yet. Add one when you log a drink.'**
  String get noToppingsYet;

  /// No description provided for @teaTypeColors.
  ///
  /// In en, this message translates to:
  /// **'Tea type colors'**
  String get teaTypeColors;

  /// No description provided for @teaTypeColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Matcha, Hojicha, Pu’er, White, Jasmine, Tieguanyin, and extras. Tap a chip to change its fill. Black, Green, and Oolong stay the pastel tile colors.'**
  String get teaTypeColorsHint;

  /// No description provided for @noExtraTypes.
  ///
  /// In en, this message translates to:
  /// **'No extra types yet. Add one when you log a drink.'**
  String get noExtraTypes;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @appFooter.
  ///
  /// In en, this message translates to:
  /// **'Tea Ranker · PWA'**
  String get appFooter;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageChinese;

  /// No description provided for @languageMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get languageMix;

  /// No description provided for @languageHint.
  ///
  /// In en, this message translates to:
  /// **'English or 繁體中文 for the whole UI. Mix keeps English chrome and shows both shop names.'**
  String get languageHint;

  /// No description provided for @avgSugar.
  ///
  /// In en, this message translates to:
  /// **'Avg sugar'**
  String get avgSugar;

  /// No description provided for @favoriteBase.
  ///
  /// In en, this message translates to:
  /// **'Favorite base'**
  String get favoriteBase;

  /// No description provided for @highestShop.
  ///
  /// In en, this message translates to:
  /// **'Highest shop'**
  String get highestShop;

  /// No description provided for @highestType.
  ///
  /// In en, this message translates to:
  /// **'Highest type'**
  String get highestType;

  /// No description provided for @moreTasteDetails.
  ///
  /// In en, this message translates to:
  /// **'More taste details'**
  String get moreTasteDetails;

  /// No description provided for @openTasteDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Open for more information'**
  String get openTasteDetailsHint;

  /// No description provided for @tasteDetails.
  ///
  /// In en, this message translates to:
  /// **'Taste details'**
  String get tasteDetails;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @avgIce.
  ///
  /// In en, this message translates to:
  /// **'Avg ice'**
  String get avgIce;

  /// No description provided for @mostVisitedShop.
  ///
  /// In en, this message translates to:
  /// **'Most visited shop'**
  String get mostVisitedShop;

  /// No description provided for @favoriteShopForBase.
  ///
  /// In en, this message translates to:
  /// **'Favorite {base} shop'**
  String favoriteShopForBase(String base);

  /// No description provided for @teaTypeRankings.
  ///
  /// In en, this message translates to:
  /// **'Tea type rankings'**
  String get teaTypeRankings;

  /// No description provided for @averagePrice.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get averagePrice;

  /// No description provided for @favoriteTopping.
  ///
  /// In en, this message translates to:
  /// **'Favorite topping'**
  String get favoriteTopping;

  /// No description provided for @daysSinceLastDrink.
  ///
  /// In en, this message translates to:
  /// **'Days since last drink'**
  String get daysSinceLastDrink;

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @milkBased.
  ///
  /// In en, this message translates to:
  /// **'Milk-based'**
  String get milkBased;

  /// No description provided for @fruitBased.
  ///
  /// In en, this message translates to:
  /// **'Fruit-based'**
  String get fruitBased;

  /// No description provided for @teaBased.
  ///
  /// In en, this message translates to:
  /// **'Tea-based'**
  String get teaBased;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your boba diary.'**
  String get signInSubtitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @needAccount.
  ///
  /// In en, this message translates to:
  /// **'Need an account? Sign up'**
  String get needAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signupHint.
  ///
  /// In en, this message translates to:
  /// **'Email confirmation is on — you’ll need to confirm before login.'**
  String get signupHint;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @creating.
  ///
  /// In en, this message translates to:
  /// **'Creating…'**
  String get creating;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @pickUsername.
  ///
  /// In en, this message translates to:
  /// **'Pick a username.'**
  String get pickUsername;

  /// No description provided for @confirmEmailNotice.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email before you sign in. Check your inbox for the link, then come back to log in.'**
  String get confirmEmailNotice;

  /// No description provided for @confirmEmailBeforeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email before signing in. Check your inbox for the link.'**
  String get confirmEmailBeforeSignIn;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Those credentials don’t match. Check your email and password.'**
  String get invalidCredentials;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in. Try again.'**
  String get signInFailed;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t create the account. Try again.'**
  String get signupFailed;

  /// No description provided for @logDrink.
  ///
  /// In en, this message translates to:
  /// **'Log a drink'**
  String get logDrink;

  /// No description provided for @editDrink.
  ///
  /// In en, this message translates to:
  /// **'Edit drink'**
  String get editDrink;

  /// No description provided for @dateVisited.
  ///
  /// In en, this message translates to:
  /// **'Date visited'**
  String get dateVisited;

  /// No description provided for @shop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shop;

  /// No description provided for @shopHint.
  ///
  /// In en, this message translates to:
  /// **'English or 中文'**
  String get shopHint;

  /// No description provided for @createdByAnotherUser.
  ///
  /// In en, this message translates to:
  /// **'Created by another user'**
  String get createdByAnotherUser;

  /// No description provided for @drink.
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get drink;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @teaType.
  ///
  /// In en, this message translates to:
  /// **'Tea type'**
  String get teaType;

  /// No description provided for @base.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get base;

  /// No description provided for @sugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get sugar;

  /// No description provided for @ice.
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get ice;

  /// No description provided for @toppings.
  ///
  /// In en, this message translates to:
  /// **'Toppings'**
  String get toppings;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get grade;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @withAnyone.
  ///
  /// In en, this message translates to:
  /// **'With anyone?'**
  String get withAnyone;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @fixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get fixed;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @addNew.
  ///
  /// In en, this message translates to:
  /// **'Add new +'**
  String get addNew;

  /// No description provided for @newTeaType.
  ///
  /// In en, this message translates to:
  /// **'New Tea Type'**
  String get newTeaType;

  /// No description provided for @newTopping.
  ///
  /// In en, this message translates to:
  /// **'New Topping'**
  String get newTopping;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameHint;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @visitMissing.
  ///
  /// In en, this message translates to:
  /// **'That visit isn’t in your log.'**
  String get visitMissing;

  /// No description provided for @milk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get milk;

  /// No description provided for @fruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get fruit;

  /// No description provided for @tea.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get tea;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Assam, Jasmine'**
  String get noteHint;

  /// No description provided for @subratingSkipHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Tap a letter, tap again to skip.'**
  String get subratingSkipHint;

  /// No description provided for @subratingTea.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get subratingTea;

  /// No description provided for @subratingToppings.
  ///
  /// In en, this message translates to:
  /// **'Toppings'**
  String get subratingToppings;

  /// No description provided for @subratingTaste.
  ///
  /// In en, this message translates to:
  /// **'Taste'**
  String get subratingTaste;

  /// No description provided for @subratingPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get subratingPrice;

  /// No description provided for @deleteVisit.
  ///
  /// In en, this message translates to:
  /// **'Delete visit'**
  String get deleteVisit;

  /// No description provided for @deleteVisitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this?'**
  String get deleteVisitConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @editShop.
  ///
  /// In en, this message translates to:
  /// **'Edit shop'**
  String get editShop;

  /// No description provided for @shopNotes.
  ///
  /// In en, this message translates to:
  /// **'Shop notes'**
  String get shopNotes;

  /// No description provided for @addShopNotes.
  ///
  /// In en, this message translates to:
  /// **'Click here to add notes about this shop'**
  String get addShopNotes;

  /// No description provided for @englishName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishName;

  /// No description provided for @chineseName.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get chineseName;

  /// No description provided for @addOrReplaceLogo.
  ///
  /// In en, this message translates to:
  /// **'Add or replace logo'**
  String get addOrReplaceLogo;

  /// No description provided for @pickMainColor.
  ///
  /// In en, this message translates to:
  /// **'Pick the main color'**
  String get pickMainColor;

  /// No description provided for @tintHomeRow.
  ///
  /// In en, this message translates to:
  /// **'Tint Home row'**
  String get tintHomeRow;

  /// No description provided for @tintStrength.
  ///
  /// In en, this message translates to:
  /// **'Tint strength'**
  String get tintStrength;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @customRgb.
  ///
  /// In en, this message translates to:
  /// **'Custom RGB'**
  String get customRgb;

  /// No description provided for @hex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get hex;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @withPrefix.
  ///
  /// In en, this message translates to:
  /// **'With '**
  String get withPrefix;

  /// No description provided for @teaTypeWith.
  ///
  /// In en, this message translates to:
  /// **'with {labeled}'**
  String teaTypeWith(String labeled);

  /// No description provided for @brightDefaults.
  ///
  /// In en, this message translates to:
  /// **'Bright defaults'**
  String get brightDefaults;

  /// No description provided for @intensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensity;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @saveDrinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save this drink. Check the form and try again.'**
  String get saveDrinkFailed;

  /// No description provided for @addToppingFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add that topping.'**
  String get addToppingFailed;

  /// No description provided for @saveTeaTypeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that tea type. Paste supabase/tea_types.sql first.'**
  String get saveTeaTypeFailed;

  /// No description provided for @addTeaTypeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add that tea type. Paste supabase/tea_types.sql first.'**
  String get addTeaTypeFailed;

  /// No description provided for @saveShopFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save shop settings. Paste supabase/shop_brands_and_logos.sql in the Supabase SQL editor.'**
  String get saveShopFailed;

  /// No description provided for @saveNotesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save shop notes. Paste supabase/zh_only_shops_and_profile_defaults.sql in the Supabase SQL editor.'**
  String get saveNotesFailed;

  /// No description provided for @deleteVisitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete that visit.'**
  String get deleteVisitFailed;

  /// No description provided for @saveFavoriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save favorite drink. Paste supabase/profiles_favorite_drink.sql in the Supabase SQL editor.'**
  String get saveFavoriteFailed;

  /// No description provided for @saveDefaultsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save defaults. Paste supabase/zh_only_shops_and_profile_defaults.sql in the Supabase SQL editor.'**
  String get saveDefaultsFailed;

  /// No description provided for @saveToppingColorFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that color. Paste supabase/toppings_color_hex.sql and supabase/toppings_color_intensity.sql in the Supabase SQL editor.'**
  String get saveToppingColorFailed;

  /// No description provided for @saveTeaTypeColorFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save that color. Paste supabase/tea_types_color_hex.sql in the Supabase SQL editor.'**
  String get saveTeaTypeColorFailed;

  /// No description provided for @saveLanguageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save language. Paste supabase/profiles_app_language.sql in the Supabase SQL editor.'**
  String get saveLanguageFailed;

  /// No description provided for @languageSqlHint.
  ///
  /// In en, this message translates to:
  /// **'Paste supabase/profiles_app_language.sql in the Supabase SQL editor.'**
  String get languageSqlHint;

  /// No description provided for @socialTitle.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get socialTitle;

  /// No description provided for @loadingFriends.
  ///
  /// In en, this message translates to:
  /// **'Loading friends…'**
  String get loadingFriends;

  /// No description provided for @loadSocialError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load Social.'**
  String get loadSocialError;

  /// No description provided for @searchUsernames.
  ///
  /// In en, this message translates to:
  /// **'Search usernames'**
  String get searchUsernames;

  /// No description provided for @searchIdle.
  ///
  /// In en, this message translates to:
  /// **'Type a username to find people on Tea Ranker.'**
  String get searchIdle;

  /// No description provided for @searchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No usernames match.'**
  String get searchEmpty;

  /// No description provided for @sendFriendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send friend request'**
  String get sendFriendRequest;

  /// No description provided for @sendingRequest.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingRequest;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requestSent;

  /// No description provided for @alreadyFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get alreadyFriends;

  /// No description provided for @invitedYou.
  ///
  /// In en, this message translates to:
  /// **'Invited you'**
  String get invitedYou;

  /// No description provided for @invitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitations;

  /// No description provided for @noInvitations.
  ///
  /// In en, this message translates to:
  /// **'No invitations right now.'**
  String get noInvitations;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @noFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Search a username to send a request.'**
  String get noFriends;

  /// No description provided for @lastDrinks.
  ///
  /// In en, this message translates to:
  /// **'Last drinks'**
  String get lastDrinks;

  /// No description provided for @loadingTheirLog.
  ///
  /// In en, this message translates to:
  /// **'Loading their log…'**
  String get loadingTheirLog;

  /// No description provided for @loadFriendError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this friend’s log.'**
  String get loadFriendError;

  /// No description provided for @hangoutInvitations.
  ///
  /// In en, this message translates to:
  /// **'Hangout invitations'**
  String get hangoutInvitations;

  /// No description provided for @hangoutSheetDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get hangoutSheetDone;

  /// No description provided for @loadingTheirDrink.
  ///
  /// In en, this message translates to:
  /// **'Loading their drink…'**
  String get loadingTheirDrink;

  /// No description provided for @loadHangoutDrinkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this drink.'**
  String get loadHangoutDrinkError;

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;

  /// No description provided for @friendFallback.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get friendFallback;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @drinksLogged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 drink logged} other{{count} drinks logged}}'**
  String drinksLogged(int count);

  /// No description provided for @favoriteDrinkLine.
  ///
  /// In en, this message translates to:
  /// **'Favorite drink  {drink}'**
  String favoriteDrinkLine(String drink);

  /// No description provided for @sendRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send that request. Paste supabase/friendships_status_and_rls.sql in the Supabase SQL editor.'**
  String get sendRequestFailed;

  /// No description provided for @acceptInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t accept that invitation.'**
  String get acceptInviteFailed;

  /// No description provided for @declineInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t decline that invitation.'**
  String get declineInviteFailed;

  /// No description provided for @openHangoutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open that hangout.'**
  String get openHangoutFailed;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @teaThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Tea theme'**
  String get teaThemeLabel;

  /// No description provided for @themeMilkTea.
  ///
  /// In en, this message translates to:
  /// **'Milk Tea'**
  String get themeMilkTea;

  /// No description provided for @themeWhiteTea.
  ///
  /// In en, this message translates to:
  /// **'White Tea'**
  String get themeWhiteTea;

  /// No description provided for @themeHoneyOolong.
  ///
  /// In en, this message translates to:
  /// **'Honey Oolong'**
  String get themeHoneyOolong;

  /// No description provided for @themeMatcha.
  ///
  /// In en, this message translates to:
  /// **'Matcha'**
  String get themeMatcha;

  /// No description provided for @themeRoastedPuer.
  ///
  /// In en, this message translates to:
  /// **'Roasted Pu’er'**
  String get themeRoastedPuer;

  /// No description provided for @showChipColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tea & topping colors'**
  String get showChipColorsTitle;

  /// No description provided for @showChipColorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show custom colors on tea types and toppings, or switch off for calm theme-matched chips.'**
  String get showChipColorsSubtitle;

  /// No description provided for @loggerSectionOrder.
  ///
  /// In en, this message translates to:
  /// **'The order'**
  String get loggerSectionOrder;

  /// No description provided for @loggerSectionTeaBase.
  ///
  /// In en, this message translates to:
  /// **'Tea & base'**
  String get loggerSectionTeaBase;

  /// No description provided for @loggerSectionToppings.
  ///
  /// In en, this message translates to:
  /// **'Toppings'**
  String get loggerSectionToppings;

  /// No description provided for @loggerSectionVerdict.
  ///
  /// In en, this message translates to:
  /// **'Verdict'**
  String get loggerSectionVerdict;

  /// No description provided for @optionalTag.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalTag;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @homeCupsLabel.
  ///
  /// In en, this message translates to:
  /// **'Cups'**
  String get homeCupsLabel;

  /// No description provided for @homeShopsLabel.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get homeShopsLabel;

  /// No description provided for @homeAvgGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg grade'**
  String get homeAvgGradeLabel;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortRecent;

  /// No description provided for @sortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get sortTopRated;

  /// No description provided for @sortMostVisited.
  ///
  /// In en, this message translates to:
  /// **'Most visited'**
  String get sortMostVisited;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

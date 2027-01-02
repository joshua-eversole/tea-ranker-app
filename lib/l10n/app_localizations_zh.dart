// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Tea Ranker';

  @override
  String get navHome => '首頁';

  @override
  String get navMap => '地圖';

  @override
  String get navSocial => '社交';

  @override
  String get navProfile => '個人檔案';

  @override
  String get welcomeBack => '歡迎回來';

  @override
  String welcomeBackName(String username) {
    return '歡迎回來，$username';
  }

  @override
  String get noDrinksYet => '還沒有飲料紀錄。';

  @override
  String get noDrinksYetShort => '還沒有飲料紀錄';

  @override
  String get logFirstDrink => '記錄第一杯';

  @override
  String get loadingLog => '正在載入你的紀錄…';

  @override
  String get loadLogError => '無法載入你的紀錄。';

  @override
  String get retry => '重試';

  @override
  String get shopsHeading => '店家';

  @override
  String visitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次造訪',
    );
    return '$_temp0';
  }

  @override
  String get rowList => '列清單';

  @override
  String get logoGrid => '標誌格狀';

  @override
  String get mapBrewing => '地圖醞釀中。';

  @override
  String get mapBrewingSub => '店家地圖標記即將推出 — 在那之前，你的紀錄仍是私人的。';

  @override
  String get profileTitle => '個人檔案';

  @override
  String get username => '使用者名稱';

  @override
  String get email => '電子郵件';

  @override
  String get password => '密碼';

  @override
  String get favoriteDrink => '最愛飲料';

  @override
  String get favoriteDrinkHint => '黑糖珍珠奶茶';

  @override
  String get tasteProfile => '口味檔案';

  @override
  String get drinkDefaults => '飲料預設';

  @override
  String get drinkDefaultsHint => '新紀錄會套用這些甜度與冰塊。';

  @override
  String get defaultSugar => '預設甜度';

  @override
  String get defaultIce => '預設冰塊';

  @override
  String get toppingColors => '配料顏色';

  @override
  String get toppingColorsHint => '點配料即可改底色。紀錄頁與造訪卡片會用同一個填色。';

  @override
  String get noToppingsYet => '還沒有配料。記錄飲料時即可新增。';

  @override
  String get teaTypeColors => '茶類顏色';

  @override
  String get teaTypeColorsHint =>
      '抹茶、焙茶、普洱、白茶、茉莉、鐵觀音與自訂茶類。點一下即可改填色。紅茶、綠茶、烏龍仍維持淡色大塊。';

  @override
  String get noExtraTypes => '還沒有額外茶類。記錄飲料時即可新增。';

  @override
  String get signOut => '登出';

  @override
  String get appFooter => 'Tea Ranker · PWA';

  @override
  String get languageLabel => '語言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '繁體中文';

  @override
  String get languageMix => 'Mix';

  @override
  String get languageHint => 'English 或繁體中文會切換整個介面。Mix 維持英文介面，並同時顯示兩種店名。';

  @override
  String get avgSugar => '平均甜度';

  @override
  String get favoriteBase => '最愛基底';

  @override
  String get highestShop => '最高分店家';

  @override
  String get highestType => '最高分茶類';

  @override
  String get moreTasteDetails => '更多口味細節';

  @override
  String get openTasteDetailsHint => '開啟更多資訊';

  @override
  String get tasteDetails => '口味細節';

  @override
  String get close => '關閉';

  @override
  String get avgIce => '平均冰塊';

  @override
  String get mostVisitedShop => '最常造訪店家';

  @override
  String favoriteShopForBase(String base) {
    return '最愛$base店家';
  }

  @override
  String get teaTypeRankings => '茶類排名';

  @override
  String get averagePrice => '平均價格';

  @override
  String get favoriteTopping => '最愛配料';

  @override
  String get daysSinceLastDrink => '距上次紀錄天數';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get milkBased => '奶茶';

  @override
  String get fruitBased => '水果茶';

  @override
  String get teaBased => '原茶';

  @override
  String get signInSubtitle => '登入你的手搖日記。';

  @override
  String get signIn => '登入';

  @override
  String get signingIn => '登入中…';

  @override
  String get needAccount => '還沒有帳號？註冊';

  @override
  String get createAccount => '建立帳號';

  @override
  String get signupHint => '此專案已開啟電子郵件確認 — 登入前請先完成確認。';

  @override
  String get signUp => '註冊';

  @override
  String get creating => '建立中…';

  @override
  String get haveAccount => '已有帳號？登入';

  @override
  String get pickUsername => '請填使用者名稱。';

  @override
  String get confirmEmailNotice => '請先到信箱點確認連結，再回來登入。';

  @override
  String get confirmEmailBeforeSignIn => '請先確認電子郵件再登入。請到信箱點開連結。';

  @override
  String get invalidCredentials => '帳號或密碼不符。請再檢查一次。';

  @override
  String get signInFailed => '無法登入，請再試一次。';

  @override
  String get signupFailed => '無法建立帳號，請再試一次。';

  @override
  String get logDrink => '記錄飲料';

  @override
  String get editDrink => '編輯飲料';

  @override
  String get dateVisited => '造訪日期';

  @override
  String get shop => '店家';

  @override
  String get shopHint => '英文或中文';

  @override
  String get createdByAnotherUser => '其他使用者建立';

  @override
  String get drink => '飲料';

  @override
  String get price => '價格';

  @override
  String get teaType => '茶類';

  @override
  String get base => '基底';

  @override
  String get sugar => '甜度';

  @override
  String get ice => '冰塊';

  @override
  String get toppings => '配料';

  @override
  String get grade => '評等';

  @override
  String get notesOptional => '備註（選填）';

  @override
  String get withAnyone => '有人同行？';

  @override
  String get save => '儲存';

  @override
  String get saving => '儲存中…';

  @override
  String get dismiss => '關閉';

  @override
  String get fixed => '固定';

  @override
  String get showMore => '顯示更多';

  @override
  String get showLess => '顯示較少';

  @override
  String get addNew => '新增 +';

  @override
  String get newTeaType => '新增茶類';

  @override
  String get newTopping => '新增配料';

  @override
  String get nameHint => '名稱';

  @override
  String get add => '新增';

  @override
  String get cancel => '取消';

  @override
  String get visitMissing => '這筆造訪不在你的紀錄裡。';

  @override
  String get milk => '奶';

  @override
  String get fruit => '果';

  @override
  String get tea => '茶';

  @override
  String get note => '備註';

  @override
  String get noteHint => '阿薩姆、茉莉';

  @override
  String get subratingSkipHint => '選填。點一次字母，再點一次可略過。';

  @override
  String get subratingTea => '茶湯';

  @override
  String get subratingToppings => '配料';

  @override
  String get subratingTaste => '口味';

  @override
  String get subratingPrice => '價格';

  @override
  String get deleteVisit => '刪除造訪';

  @override
  String get deleteVisitConfirm => '確定要刪除這筆嗎？';

  @override
  String get delete => '刪除';

  @override
  String get editShop => '編輯店家';

  @override
  String get shopNotes => '店家備註';

  @override
  String get addShopNotes => '點這裡新增這間店的備註';

  @override
  String get englishName => 'English';

  @override
  String get chineseName => '中文';

  @override
  String get addOrReplaceLogo => '新增或更換標誌';

  @override
  String get pickMainColor => '選擇主色';

  @override
  String get tintHomeRow => '為首頁列上色';

  @override
  String get tintStrength => '上色強度';

  @override
  String get custom => '自訂';

  @override
  String get customRgb => '自訂 RGB';

  @override
  String get hex => 'Hex';

  @override
  String get edit => '編輯';

  @override
  String get withPrefix => '與 ';

  @override
  String teaTypeWith(String labeled) {
    return '搭配 $labeled';
  }

  @override
  String get brightDefaults => '明亮預設色';

  @override
  String get intensity => '濃度';

  @override
  String get preview => '預覽';

  @override
  String get saveDrinkFailed => '無法儲存這杯。請檢查表單後再試。';

  @override
  String get addToppingFailed => '無法新增那個配料。';

  @override
  String get saveTeaTypeFailed =>
      '無法儲存茶類。請先在 SQL 編輯器貼上 supabase/tea_types.sql。';

  @override
  String get addTeaTypeFailed => '無法新增茶類。請先在 SQL 編輯器貼上 supabase/tea_types.sql。';

  @override
  String get saveShopFailed =>
      '無法儲存店家設定。請在 SQL 編輯器貼上 supabase/shop_brands_and_logos.sql。';

  @override
  String get saveNotesFailed =>
      '無法儲存店家備註。請在 SQL 編輯器貼上 supabase/zh_only_shops_and_profile_defaults.sql。';

  @override
  String get deleteVisitFailed => '無法刪除這筆造訪。';

  @override
  String get saveFavoriteFailed =>
      '無法儲存最愛飲料。請在 SQL 編輯器貼上 supabase/profiles_favorite_drink.sql。';

  @override
  String get saveDefaultsFailed =>
      '無法儲存預設。請在 SQL 編輯器貼上 supabase/zh_only_shops_and_profile_defaults.sql。';

  @override
  String get saveToppingColorFailed =>
      '無法儲存顏色。請在 SQL 編輯器貼上 supabase/toppings_color_hex.sql 與 supabase/toppings_color_intensity.sql。';

  @override
  String get saveTeaTypeColorFailed =>
      '無法儲存顏色。請在 SQL 編輯器貼上 supabase/tea_types_color_hex.sql。';

  @override
  String get saveLanguageFailed =>
      '無法儲存語言。請在 SQL 編輯器貼上 supabase/profiles_app_language.sql。';

  @override
  String get languageSqlHint =>
      '請在 SQL 編輯器貼上 supabase/profiles_app_language.sql。';

  @override
  String get socialTitle => '社交';

  @override
  String get loadingFriends => '正在載入好友…';

  @override
  String get loadSocialError => '無法載入社交。';

  @override
  String get searchUsernames => '搜尋使用者名稱';

  @override
  String get searchIdle => '輸入使用者名稱來找 Tea Ranker 上的人。';

  @override
  String get searchEmpty => '沒有符合的使用者名稱。';

  @override
  String get sendFriendRequest => '送出好友邀請';

  @override
  String get sendingRequest => '送出中…';

  @override
  String get requestSent => '已邀請';

  @override
  String get alreadyFriends => '好友';

  @override
  String get invitedYou => '邀請了你';

  @override
  String get invitations => '邀請';

  @override
  String get noInvitations => '目前沒有邀請。';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒絕';

  @override
  String get friendsTitle => '好友';

  @override
  String get noFriends => '還沒有好友。搜尋使用者名稱來送出邀請。';

  @override
  String get lastDrinks => '最近飲料';

  @override
  String get loadingTheirLog => '正在載入他們的紀錄…';

  @override
  String get loadFriendError => '無法載入這位好友的紀錄。';

  @override
  String get hangoutInvitations => '揪團邀請';

  @override
  String get hangoutSheetDone => '完成';

  @override
  String get loadingTheirDrink => '正在載入他們的飲料…';

  @override
  String get loadHangoutDrinkError => '無法載入這杯飲料。';

  @override
  String get someone => '某人';

  @override
  String get friendFallback => '好友';

  @override
  String get back => '返回';

  @override
  String drinksLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 杯紀錄',
    );
    return '$_temp0';
  }

  @override
  String favoriteDrinkLine(String drink) {
    return '最愛飲料  $drink';
  }

  @override
  String get sendRequestFailed =>
      '無法送出邀請。請在 SQL 編輯器貼上 supabase/friendships_status_and_rls.sql。';

  @override
  String get acceptInviteFailed => '無法接受該邀請。';

  @override
  String get declineInviteFailed => '無法拒絕該邀請。';

  @override
  String get openHangoutFailed => '無法開啟該揪團。';

  @override
  String get appearanceTitle => '外觀';

  @override
  String get teaThemeLabel => '茶飲主題';

  @override
  String get themeMilkTea => '奶茶';

  @override
  String get themeWhiteTea => '白茶';

  @override
  String get themeHoneyOolong => '蜜香烏龍';

  @override
  String get themeMatcha => '抹茶';

  @override
  String get themeRoastedPuer => '熟普洱';

  @override
  String get showChipColorsTitle => '茶種與配料顏色';

  @override
  String get showChipColorsSubtitle => '在茶種與配料標籤顯示自訂顏色，關閉則使用柔和主題色。';

  @override
  String get loggerSectionOrder => '飲料資訊';

  @override
  String get loggerSectionTeaBase => '茶種與基底';

  @override
  String get loggerSectionToppings => '配料';

  @override
  String get loggerSectionVerdict => '評分';

  @override
  String get optionalTag => '選填';

  @override
  String get today => '今天';

  @override
  String get homeCupsLabel => '杯數';

  @override
  String get homeShopsLabel => '店家';

  @override
  String get homeAvgGradeLabel => '平均評分';

  @override
  String get sortRecent => '最近';

  @override
  String get sortTopRated => '最高分';

  @override
  String get sortMostVisited => '最常喝';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Tea Ranker';

  @override
  String get navHome => '首頁';

  @override
  String get navMap => '地圖';

  @override
  String get navSocial => '社交';

  @override
  String get navProfile => '個人檔案';

  @override
  String get welcomeBack => '歡迎回來';

  @override
  String welcomeBackName(String username) {
    return '歡迎回來，$username';
  }

  @override
  String get noDrinksYet => '還沒有飲料紀錄。';

  @override
  String get noDrinksYetShort => '還沒有飲料紀錄';

  @override
  String get logFirstDrink => '記錄第一杯';

  @override
  String get loadingLog => '正在載入你的紀錄…';

  @override
  String get loadLogError => '無法載入你的紀錄。';

  @override
  String get retry => '重試';

  @override
  String get shopsHeading => '店家';

  @override
  String visitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次造訪',
    );
    return '$_temp0';
  }

  @override
  String get rowList => '列清單';

  @override
  String get logoGrid => '標誌格狀';

  @override
  String get mapBrewing => '地圖醞釀中。';

  @override
  String get mapBrewingSub => '店家地圖標記即將推出 — 在那之前，你的紀錄仍是私人的。';

  @override
  String get profileTitle => '個人檔案';

  @override
  String get username => '使用者名稱';

  @override
  String get email => '電子郵件';

  @override
  String get password => '密碼';

  @override
  String get favoriteDrink => '最愛飲料';

  @override
  String get favoriteDrinkHint => '黑糖珍珠奶茶';

  @override
  String get tasteProfile => '口味檔案';

  @override
  String get drinkDefaults => '飲料預設';

  @override
  String get drinkDefaultsHint => '新紀錄會套用這些甜度與冰塊。';

  @override
  String get defaultSugar => '預設甜度';

  @override
  String get defaultIce => '預設冰塊';

  @override
  String get toppingColors => '配料顏色';

  @override
  String get toppingColorsHint => '點配料即可改底色。紀錄頁與造訪卡片會用同一個填色。';

  @override
  String get noToppingsYet => '還沒有配料。記錄飲料時即可新增。';

  @override
  String get teaTypeColors => '茶類顏色';

  @override
  String get teaTypeColorsHint =>
      '抹茶、焙茶、普洱、白茶、茉莉、鐵觀音與自訂茶類。點一下即可改填色。紅茶、綠茶、烏龍仍維持淡色大塊。';

  @override
  String get noExtraTypes => '還沒有額外茶類。記錄飲料時即可新增。';

  @override
  String get signOut => '登出';

  @override
  String get appFooter => 'Tea Ranker · PWA';

  @override
  String get languageLabel => '語言';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '繁體中文';

  @override
  String get languageMix => 'Mix';

  @override
  String get languageHint => 'English 或繁體中文會切換整個介面。Mix 維持英文介面，並同時顯示兩種店名。';

  @override
  String get avgSugar => '平均甜度';

  @override
  String get favoriteBase => '最愛基底';

  @override
  String get highestShop => '最高分店家';

  @override
  String get highestType => '最高分茶類';

  @override
  String get moreTasteDetails => '更多口味細節';

  @override
  String get openTasteDetailsHint => '開啟更多資訊';

  @override
  String get tasteDetails => '口味細節';

  @override
  String get close => '關閉';

  @override
  String get avgIce => '平均冰塊';

  @override
  String get mostVisitedShop => '最常造訪店家';

  @override
  String favoriteShopForBase(String base) {
    return '最愛$base店家';
  }

  @override
  String get teaTypeRankings => '茶類排名';

  @override
  String get averagePrice => '平均價格';

  @override
  String get favoriteTopping => '最愛配料';

  @override
  String get daysSinceLastDrink => '距上次紀錄天數';

  @override
  String dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get milkBased => '奶茶';

  @override
  String get fruitBased => '水果茶';

  @override
  String get teaBased => '原茶';

  @override
  String get signInSubtitle => '登入你的手搖日記。';

  @override
  String get signIn => '登入';

  @override
  String get signingIn => '登入中…';

  @override
  String get needAccount => '還沒有帳號？註冊';

  @override
  String get createAccount => '建立帳號';

  @override
  String get signupHint => '此專案已開啟電子郵件確認 — 登入前請先完成確認。';

  @override
  String get signUp => '註冊';

  @override
  String get creating => '建立中…';

  @override
  String get haveAccount => '已有帳號？登入';

  @override
  String get pickUsername => '請填使用者名稱。';

  @override
  String get confirmEmailNotice => '請先到信箱點確認連結，再回來登入。';

  @override
  String get confirmEmailBeforeSignIn => '請先確認電子郵件再登入。請到信箱點開連結。';

  @override
  String get invalidCredentials => '帳號或密碼不符。請再檢查一次。';

  @override
  String get signInFailed => '無法登入，請再試一次。';

  @override
  String get signupFailed => '無法建立帳號，請再試一次。';

  @override
  String get logDrink => '記錄飲料';

  @override
  String get editDrink => '編輯飲料';

  @override
  String get dateVisited => '造訪日期';

  @override
  String get shop => '店家';

  @override
  String get shopHint => '英文或中文';

  @override
  String get createdByAnotherUser => '其他使用者建立';

  @override
  String get drink => '飲料';

  @override
  String get price => '價格';

  @override
  String get teaType => '茶類';

  @override
  String get base => '基底';

  @override
  String get sugar => '甜度';

  @override
  String get ice => '冰塊';

  @override
  String get toppings => '配料';

  @override
  String get grade => '評等';

  @override
  String get notesOptional => '備註（選填）';

  @override
  String get withAnyone => '有人同行？';

  @override
  String get save => '儲存';

  @override
  String get saving => '儲存中…';

  @override
  String get dismiss => '關閉';

  @override
  String get fixed => '固定';

  @override
  String get showMore => '顯示更多';

  @override
  String get showLess => '顯示較少';

  @override
  String get addNew => '新增 +';

  @override
  String get newTeaType => '新增茶類';

  @override
  String get newTopping => '新增配料';

  @override
  String get nameHint => '名稱';

  @override
  String get add => '新增';

  @override
  String get cancel => '取消';

  @override
  String get visitMissing => '這筆造訪不在你的紀錄裡。';

  @override
  String get milk => '奶';

  @override
  String get fruit => '果';

  @override
  String get tea => '茶';

  @override
  String get note => '備註';

  @override
  String get noteHint => '阿薩姆、茉莉';

  @override
  String get subratingSkipHint => '選填。點一次字母，再點一次可略過。';

  @override
  String get subratingTea => '茶湯';

  @override
  String get subratingToppings => '配料';

  @override
  String get subratingTaste => '口味';

  @override
  String get subratingPrice => '價格';

  @override
  String get deleteVisit => '刪除造訪';

  @override
  String get deleteVisitConfirm => '確定要刪除這筆嗎？';

  @override
  String get delete => '刪除';

  @override
  String get editShop => '編輯店家';

  @override
  String get shopNotes => '店家備註';

  @override
  String get addShopNotes => '點這裡新增這間店的備註';

  @override
  String get englishName => 'English';

  @override
  String get chineseName => '中文';

  @override
  String get addOrReplaceLogo => '新增或更換標誌';

  @override
  String get pickMainColor => '選擇主色';

  @override
  String get tintHomeRow => '為首頁列上色';

  @override
  String get tintStrength => '上色強度';

  @override
  String get custom => '自訂';

  @override
  String get customRgb => '自訂 RGB';

  @override
  String get hex => 'Hex';

  @override
  String get edit => '編輯';

  @override
  String get withPrefix => '與 ';

  @override
  String teaTypeWith(String labeled) {
    return '搭配 $labeled';
  }

  @override
  String get brightDefaults => '明亮預設色';

  @override
  String get intensity => '濃度';

  @override
  String get preview => '預覽';

  @override
  String get saveDrinkFailed => '無法儲存這杯。請檢查表單後再試。';

  @override
  String get addToppingFailed => '無法新增那個配料。';

  @override
  String get saveTeaTypeFailed =>
      '無法儲存茶類。請先在 SQL 編輯器貼上 supabase/tea_types.sql。';

  @override
  String get addTeaTypeFailed => '無法新增茶類。請先在 SQL 編輯器貼上 supabase/tea_types.sql。';

  @override
  String get saveShopFailed =>
      '無法儲存店家設定。請在 SQL 編輯器貼上 supabase/shop_brands_and_logos.sql。';

  @override
  String get saveNotesFailed =>
      '無法儲存店家備註。請在 SQL 編輯器貼上 supabase/zh_only_shops_and_profile_defaults.sql。';

  @override
  String get deleteVisitFailed => '無法刪除這筆造訪。';

  @override
  String get saveFavoriteFailed =>
      '無法儲存最愛飲料。請在 SQL 編輯器貼上 supabase/profiles_favorite_drink.sql。';

  @override
  String get saveDefaultsFailed =>
      '無法儲存預設。請在 SQL 編輯器貼上 supabase/zh_only_shops_and_profile_defaults.sql。';

  @override
  String get saveToppingColorFailed =>
      '無法儲存顏色。請在 SQL 編輯器貼上 supabase/toppings_color_hex.sql 與 supabase/toppings_color_intensity.sql。';

  @override
  String get saveTeaTypeColorFailed =>
      '無法儲存顏色。請在 SQL 編輯器貼上 supabase/tea_types_color_hex.sql。';

  @override
  String get saveLanguageFailed =>
      '無法儲存語言。請在 SQL 編輯器貼上 supabase/profiles_app_language.sql。';

  @override
  String get languageSqlHint =>
      '請在 SQL 編輯器貼上 supabase/profiles_app_language.sql。';

  @override
  String get socialTitle => '社交';

  @override
  String get loadingFriends => '正在載入好友…';

  @override
  String get loadSocialError => '無法載入社交。';

  @override
  String get searchUsernames => '搜尋使用者名稱';

  @override
  String get searchIdle => '輸入使用者名稱來找 Tea Ranker 上的人。';

  @override
  String get searchEmpty => '沒有符合的使用者名稱。';

  @override
  String get sendFriendRequest => '送出好友邀請';

  @override
  String get sendingRequest => '送出中…';

  @override
  String get requestSent => '已邀請';

  @override
  String get alreadyFriends => '好友';

  @override
  String get invitedYou => '邀請了你';

  @override
  String get invitations => '邀請';

  @override
  String get noInvitations => '目前沒有邀請。';

  @override
  String get accept => '接受';

  @override
  String get decline => '拒絕';

  @override
  String get friendsTitle => '好友';

  @override
  String get noFriends => '還沒有好友。搜尋使用者名稱來送出邀請。';

  @override
  String get lastDrinks => '最近飲料';

  @override
  String get loadingTheirLog => '正在載入他們的紀錄…';

  @override
  String get loadFriendError => '無法載入這位好友的紀錄。';

  @override
  String get hangoutInvitations => '揪團邀請';

  @override
  String get hangoutSheetDone => '完成';

  @override
  String get loadingTheirDrink => '正在載入他們的飲料…';

  @override
  String get loadHangoutDrinkError => '無法載入這杯飲料。';

  @override
  String get someone => '某人';

  @override
  String get friendFallback => '好友';

  @override
  String get back => '返回';

  @override
  String drinksLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 杯紀錄',
    );
    return '$_temp0';
  }

  @override
  String favoriteDrinkLine(String drink) {
    return '最愛飲料  $drink';
  }

  @override
  String get sendRequestFailed =>
      '無法送出邀請。請在 SQL 編輯器貼上 supabase/friendships_status_and_rls.sql。';

  @override
  String get acceptInviteFailed => '無法接受該邀請。';

  @override
  String get declineInviteFailed => '無法拒絕該邀請。';

  @override
  String get openHangoutFailed => '無法開啟該揪團。';

  @override
  String get appearanceTitle => '外觀';

  @override
  String get teaThemeLabel => '茶飲主題';

  @override
  String get themeMilkTea => '奶茶';

  @override
  String get themeWhiteTea => '白茶';

  @override
  String get themeHoneyOolong => '蜜香烏龍';

  @override
  String get themeMatcha => '抹茶';

  @override
  String get themeRoastedPuer => '熟普洱';

  @override
  String get showChipColorsTitle => '茶種與配料顏色';

  @override
  String get showChipColorsSubtitle => '在茶種與配料標籤顯示自訂顏色，關閉則使用柔和主題色。';

  @override
  String get loggerSectionOrder => '飲料資訊';

  @override
  String get loggerSectionTeaBase => '茶種與基底';

  @override
  String get loggerSectionToppings => '配料';

  @override
  String get loggerSectionVerdict => '評分';

  @override
  String get optionalTag => '選填';

  @override
  String get today => '今天';

  @override
  String get homeCupsLabel => '杯數';

  @override
  String get homeShopsLabel => '店家';

  @override
  String get homeAvgGradeLabel => '平均評分';

  @override
  String get sortRecent => '最近';

  @override
  String get sortTopRated => '最高分';

  @override
  String get sortMostVisited => '最常喝';
}

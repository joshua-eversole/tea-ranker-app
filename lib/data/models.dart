import 'package:flutter/widgets.dart';

import '../grading/grade.dart';
import 'tea_types.dart';

int snapPercent(int value) {
  final clamped = value.clamp(0, 100);
  return ((clamped / 10).round() * 10).clamp(0, 100);
}

/// Home shop feed: current row cards vs logo-circle grid.
enum HomeFeedLayout {
  list,
  grid;

  String get columnValue => name;

  static HomeFeedLayout fromColumn(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'grid':
        return HomeFeedLayout.grid;
      default:
        return HomeFeedLayout.list;
    }
  }
}

const kHomeFeedLayoutSqlHint =
    'Paste supabase/profiles_home_feed_layout.sql in the Supabase SQL editor.';

/// Profile language: English chrome, Traditional Chinese chrome, or Mix.
enum AppLanguage {
  en,
  zh,
  mix;

  String get columnValue => name;

  static AppLanguage fromColumn(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'en':
        return AppLanguage.en;
      case 'zh':
        return AppLanguage.zh;
      default:
        return AppLanguage.mix;
    }
  }

  /// Mix and English both use English chrome. zh uses zh_Hant.
  Locale get materialLocale => this == AppLanguage.zh
      ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
      : const Locale('en');
}

const kAppLanguageSqlHint =
    'Paste supabase/profiles_app_language.sql in the Supabase SQL editor.';

/// One-line shop name for the current language. Autocomplete still matches
/// English, Chinese, and the mix `English / 中文` form.
String shopLineName(ShopRow shop, AppLanguage language) {
  final en = shop.englishName;
  final zh = shop.chineseName;
  switch (language) {
    case AppLanguage.en:
      return en ?? zh ?? '';
    case AppLanguage.zh:
      return zh ?? en ?? '';
    case AppLanguage.mix:
      return shop.displayName;
  }
}

class ProfileRow {
  const ProfileRow({
    required this.id,
    required this.username,
    this.defaultSugarPercent = 50,
    this.defaultIcePercent = 50,
    this.favoriteDrink,
    this.homeFeedLayout = HomeFeedLayout.list,
    this.appLanguage = AppLanguage.mix,
  });
  final String id;
  final String username;
  final int defaultSugarPercent;
  final int defaultIcePercent;

  /// User-set on Profile. Not inferred. Null when empty / unset.
  final String? favoriteDrink;

  /// Home shop feed layout. Default row list. Persisted on profiles.
  final HomeFeedLayout homeFeedLayout;

  /// UI language. Default mix. Persisted on profiles.
  final AppLanguage appLanguage;

  factory ProfileRow.fromMap(Map<String, dynamic> map) => ProfileRow(
    id: map['id'] as String,
    username: (map['username'] as String?) ?? '',
    defaultSugarPercent: snapPercent(
      (map['default_sugar_percent'] as num?)?.toInt() ?? 50,
    ),
    defaultIcePercent: snapPercent(
      (map['default_ice_percent'] as num?)?.toInt() ?? 50,
    ),
    favoriteDrink: trimToNull(map['favorite_drink'] as String?),
    homeFeedLayout: HomeFeedLayout.fromColumn(
      map['home_feed_layout'] as String?,
    ),
    appLanguage: AppLanguage.fromColumn(map['app_language'] as String?),
  );

  ProfileRow copyWith({
    String? username,
    int? defaultSugarPercent,
    int? defaultIcePercent,
    String? favoriteDrink,
    bool clearFavoriteDrink = false,
    HomeFeedLayout? homeFeedLayout,
    AppLanguage? appLanguage,
  }) {
    return ProfileRow(
      id: id,
      username: username ?? this.username,
      defaultSugarPercent: defaultSugarPercent ?? this.defaultSugarPercent,
      defaultIcePercent: defaultIcePercent ?? this.defaultIcePercent,
      favoriteDrink: clearFavoriteDrink
          ? null
          : (favoriteDrink ?? this.favoriteDrink),
      homeFeedLayout: homeFeedLayout ?? this.homeFeedLayout,
      appLanguage: appLanguage ?? this.appLanguage,
    );
  }
}

final _latin = RegExp(r'[A-Za-z]');
final _cjk = RegExp(r'[\u3400-\u9FFF\uF900-\uFAFF]');

/// Logger heuristic: CJK with no Latin letters → save as `name_zh` only.
bool looksLikeChineseOnly(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return false;
  return _cjk.hasMatch(t) && !_latin.hasMatch(t);
}

String? trimToNull(String? value) {
  final t = value?.trim();
  if (t == null || t.isEmpty) return null;
  return t;
}

class ShopRow {
  const ShopRow({
    required this.id,
    this.name,
    required this.userId,
    required this.isUserAdded,
    this.nameZh,
    this.notes,
  });

  final String id;

  /// English name (`shops.name`). Null when the shop is Chinese-only.
  final String? name;

  /// Optional Chinese name (`shops.name_zh`).
  final String? nameZh;

  /// Shop-level notes (`shops.notes`), not drink notes.
  final String? notes;
  final String? userId;
  final bool isUserAdded;

  String? get englishName => trimToNull(name);

  String? get chineseName => trimToNull(nameZh);

  /// `English / 中文` when both exist; otherwise the one that exists.
  String get displayName {
    final en = englishName;
    final zh = chineseName;
    if (en != null && zh != null) return '$en / $zh';
    return en ?? zh ?? '';
  }

  bool matchesNeedle(String raw) {
    final n = raw.trim().toLowerCase();
    if (n.isEmpty) return false;
    if (englishName?.toLowerCase() == n) return true;
    if (chineseName?.toLowerCase() == n) return true;
    if (displayName.toLowerCase() == n) return true;
    return false;
  }

  factory ShopRow.fromMap(Map<String, dynamic> map) => ShopRow(
    id: map['id'] as String,
    name: map['name'] as String?,
    nameZh: map['name_zh'] as String?,
    notes: map['notes'] as String?,
    userId: map['user_id'] as String?,
    isUserAdded: map['is_user_added'] as bool? ?? true,
  );

  ShopRow copyWith({
    String? name,
    String? nameZh,
    String? notes,
    bool clearName = false,
    bool clearNameZh = false,
    bool clearNotes = false,
  }) {
    return ShopRow(
      id: id,
      name: clearName ? null : (name ?? this.name),
      nameZh: clearNameZh ? null : (nameZh ?? this.nameZh),
      notes: clearNotes ? null : (notes ?? this.notes),
      userId: userId,
      isUserAdded: isUserAdded,
    );
  }
}

Map<String, dynamic> shopCreateColumns(String raw) {
  final trimmed = raw.trim();
  if (looksLikeChineseOnly(trimmed)) {
    return {'name': null, 'name_zh': trimmed};
  }
  return {'name': trimmed, 'name_zh': null};
}

class ToppingRow {
  const ToppingRow({
    required this.id,
    required this.name,
    required this.userId,
    required this.isUserAdded,
    this.colorHex,
    this.colorIntensity,
  });

  final String id;
  final String name;
  final String? userId;
  final bool isUserAdded;

  /// Chip fill `#RRGGBB`. Null until the SQL snippet is applied / row is colored.
  final String? colorHex;

  /// 0–100. Null until `color_intensity` is migrated; treat as 100.
  final int? colorIntensity;

  factory ToppingRow.fromMap(Map<String, dynamic> map) => ToppingRow(
    id: map['id'] as String,
    name: map['name'] as String,
    userId: map['user_id'] as String?,
    isUserAdded: map['is_user_added'] as bool? ?? true,
    colorHex: map['color_hex'] as String?,
    colorIntensity: (map['color_intensity'] as num?)?.toInt(),
  );

  ToppingRow copyWith({String? colorHex, int? colorIntensity}) {
    return ToppingRow(
      id: id,
      name: name,
      userId: userId,
      isUserAdded: isUserAdded,
      colorHex: colorHex ?? this.colorHex,
      colorIntensity: colorIntensity ?? this.colorIntensity,
    );
  }
}

class DrinkEntryRow {
  const DrinkEntryRow({
    required this.id,
    required this.userId,
    required this.shopId,
    required this.teaName,
    required this.drinkType,
    this.sugarLevel,
    this.iceLevel,
    required this.price,
    required this.grade,
    required this.overallGrade,
    required this.notes,
    required this.loggedAt,
    this.hangoutId,
    this.teaTypeId,
    this.teaTypeNote,
    this.teaType,
    this.shop,
    this.toppings = const [],
    this.companions = const [],
    this.ratingTea,
    this.ratingToppings,
    this.ratingTaste,
    this.ratingPrice,
  });

  final String id;
  final String userId;
  final String shopId;
  final String teaName;
  final String drinkType;

  /// Null = Fixed / unassigned (shop specials). Do not treat as 0.
  final int? sugarLevel;
  final int? iceLevel;
  final double price;
  final int? grade;
  final String? overallGrade;
  final String? notes;
  final DateTime loggedAt;
  final String? hangoutId;
  final String? teaTypeId;
  final String? teaTypeNote;
  final TeaTypeRow? teaType;
  final ShopRow? shop;
  final List<ToppingRow> toppings;
  final List<DrinkCompanionView> companions;

  /// Optional subratings 0–5. Null = skipped (not F).
  final int? ratingTea;
  final int? ratingToppings;
  final int? ratingTaste;
  final int? ratingPrice;

  LetterGrade? get teaRating =>
      ratingTea == null ? null : LetterGrade.fromPoints(ratingTea!);
  LetterGrade? get toppingsRating =>
      ratingToppings == null ? null : LetterGrade.fromPoints(ratingToppings!);
  LetterGrade? get tasteRating =>
      ratingTaste == null ? null : LetterGrade.fromPoints(ratingTaste!);
  LetterGrade? get priceRating =>
      ratingPrice == null ? null : LetterGrade.fromPoints(ratingPrice!);

  LetterGrade? get letter {
    if (grade != null) return LetterGrade.fromPoints(grade!);
    return LetterGrade.fromOverall(overallGrade);
  }

  /// `with {Type} Tea` or `with {Type} Tea - {note}`. Null when no type is set.
  String? get teaTypeLine =>
      teaTypeCardLine(typeName: teaType?.name, note: teaTypeNote);

  factory DrinkEntryRow.fromMap(Map<String, dynamic> map) {
    ShopRow? shop;
    final rawShop = map['shops'];
    if (rawShop is Map<String, dynamic>) {
      shop = ShopRow.fromMap(rawShop);
    }

    final toppings = <ToppingRow>[];
    final joins = map['drink_toppings'];
    if (joins is List) {
      for (final join in joins) {
        if (join is Map<String, dynamic>) {
          final t = join['toppings'];
          if (t is Map<String, dynamic>) {
            toppings.add(ToppingRow.fromMap(t));
          }
        }
      }
    }

    TeaTypeRow? teaType;
    final rawType = map['tea_types'];
    if (rawType is Map<String, dynamic>) {
      teaType = TeaTypeRow.fromMap(rawType);
    }

    return DrinkEntryRow(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      shopId: map['shop_id'] as String,
      teaName: map['tea_name'] as String,
      drinkType: map['drink_type'] as String,
      sugarLevel: (map['sugar_level'] as num?)?.toInt(),
      iceLevel: (map['ice_level'] as num?)?.toInt(),
      price: (map['price'] as num).toDouble(),
      grade: (map['grade'] as num?)?.toInt(),
      overallGrade: map['overall_grade'] as String?,
      notes: map['notes'] as String?,
      loggedAt: DateTime.parse(map['logged_at'] as String).toLocal(),
      hangoutId: map['hangout_id'] as String?,
      teaTypeId: map['tea_type_id'] as String? ?? teaType?.id,
      teaTypeNote: map['tea_type_note'] as String?,
      teaType: teaType,
      shop: shop,
      toppings: toppings,
      ratingTea: (map['rating_tea'] as num?)?.toInt(),
      ratingToppings: (map['rating_toppings'] as num?)?.toInt(),
      ratingTaste: (map['rating_taste'] as num?)?.toInt(),
      ratingPrice: (map['rating_price'] as num?)?.toInt(),
    );
  }

  DrinkEntryRow withRelations({
    ShopRow? shop,
    List<ToppingRow>? toppings,
    List<DrinkCompanionView>? companions,
    String? hangoutId,
    TeaTypeRow? teaType,
    String? teaTypeNote,
  }) {
    return DrinkEntryRow(
      id: id,
      userId: userId,
      shopId: shopId,
      teaName: teaName,
      drinkType: drinkType,
      sugarLevel: sugarLevel,
      iceLevel: iceLevel,
      price: price,
      grade: grade,
      overallGrade: overallGrade,
      notes: notes,
      loggedAt: loggedAt,
      hangoutId: hangoutId ?? this.hangoutId,
      teaTypeId: teaType?.id ?? teaTypeId,
      teaTypeNote: teaTypeNote ?? this.teaTypeNote,
      teaType: teaType ?? this.teaType,
      shop: shop ?? this.shop,
      toppings: toppings ?? this.toppings,
      companions: companions ?? this.companions,
      ratingTea: ratingTea,
      ratingToppings: ratingToppings,
      ratingTaste: ratingTaste,
      ratingPrice: ratingPrice,
    );
  }
}

class DrinkCompanionView {
  const DrinkCompanionView({
    required this.userId,
    required this.username,
    this.peerDrinkId,
    this.inviteStatus,
  });

  final String userId;
  final String username;
  final String? peerDrinkId;
  final String? inviteStatus;

  bool get hasLinkedPeer => peerDrinkId != null && peerDrinkId!.isNotEmpty;
}

class ShopFeedItem {
  const ShopFeedItem({
    required this.shop,
    required this.visitCount,
    required this.averageGrade,
    required this.lastLoggedAt,
  });

  final ShopRow shop;
  final int visitCount;
  final double averageGrade;
  final DateTime lastLoggedAt;

  AggregateBand? get band => bandForAverage(averageGrade);
}

class FavoriteShopForBase {
  const FavoriteShopForBase({
    required this.drinkType,
    required this.shop,
    required this.averageGrade,
  });

  final String drinkType;
  final ShopRow shop;
  final double averageGrade;

  AggregateBand? get band => bandForAverage(averageGrade);
}

/// One logged tea type, ranked by `avg(grade)` (not count).
class TeaTypeRanking {
  const TeaTypeRanking({
    required this.type,
    required this.averageGrade,
    required this.lastLoggedAt,
  });

  final TeaTypeRow type;
  final double averageGrade;
  final DateTime lastLoggedAt;

  AggregateBand? get band => bandForAverage(averageGrade);
}

class TasteProfile {
  const TasteProfile({
    required this.entries,
    required this.shops,
    required this.averageSugarPercent,
    required this.favoriteBase,
    required this.highestRatedShop,
    required this.shopFeed,
    this.averageIcePercent,
    this.mostVisitedShop,
    this.favoriteShopsByBase = const [],
    this.teaTypeRankings = const [],
    this.averagePrice,
    this.favoriteTopping,
    this.favoriteToppingColorHex,
    this.favoriteToppingIntensity,
    this.daysSinceLastDrink,
  });

  final List<DrinkEntryRow> entries;
  final List<ShopRow> shops;
  final int? averageSugarPercent;
  final String? favoriteBase;
  final ShopFeedItem? highestRatedShop;
  final List<ShopFeedItem> shopFeed;
  final int? averageIcePercent;
  final ShopFeedItem? mostVisitedShop;
  final List<FavoriteShopForBase> favoriteShopsByBase;
  final List<TeaTypeRanking> teaTypeRankings;
  final double? averagePrice;
  final String? favoriteTopping;
  final String? favoriteToppingColorHex;
  final int? favoriteToppingIntensity;
  final int? daysSinceLastDrink;

  bool get isEmpty => entries.isEmpty;

  /// Highest `avg(grade)` among logged types; null when none have a type.
  TeaTypeRanking? get highestRatedType =>
      teaTypeRankings.isEmpty ? null : teaTypeRankings.first;
}

const drinkBases = <String>[kDrinkTypeMilk, kDrinkTypeTea, kDrinkTypeFruit];

const newUserToppingSeeds = <String>[
  'Boba',
  'Grass Jelly',
  'Coconut Jelly',
  'Cheese Foam',
  'Aloe',
];

/// Grey catalog row shown below the divider with extras. Not a color-picker topping.
const kOtherToppingName = 'Other';

/// Default single-row logger chips in display order (five core defaults).
const loggerPopularToppingNames = <String>[
  ...newUserToppingSeeds,
];

class ChainShopSeed {
  const ChainShopSeed({required this.name, required this.nameZh});
  final String name;
  final String nameZh;
}

/// Well-known Taiwan chains for a true new user. English in `name`, Chinese in `name_zh`.
const newUserShopSeeds = <ChainShopSeed>[
  ChainShopSeed(name: '50 Lan', nameZh: '五十嵐'),
  ChainShopSeed(name: 'Comebuy', nameZh: '清心福全'),
  ChainShopSeed(name: 'Chun Shui Tang', nameZh: '春水堂'),
  ChainShopSeed(name: 'TP Tea', nameZh: '茶湯會'),
  ChainShopSeed(name: 'Milksha', nameZh: '迷客夏'),
  ChainShopSeed(name: 'Kebuke', nameZh: '可不可熟成紅茶'),
  ChainShopSeed(name: 'Macu', nameZh: '麻古茶坊'),
  ChainShopSeed(name: 'WOOTEA', nameZh: '五桐號'),
  ChainShopSeed(name: 'Tiger Sugar', nameZh: '老虎堂'),
  ChainShopSeed(name: 'Yi Fang', nameZh: '一芳水果茶'),
  ChainShopSeed(name: 'Dayungs', nameZh: '大苑子'),
  ChainShopSeed(name: 'Presotea', nameZh: '鮮茶道'),
  ChainShopSeed(name: 'Gong Cha', nameZh: '貢茶'),
  ChainShopSeed(name: 'Chatime', nameZh: '日出茶太'),
  ChainShopSeed(name: 'Sharetea', nameZh: '歇腳亭'),
  ChainShopSeed(name: 'CoCo', nameZh: '都可'),
  ChainShopSeed(name: 'Wanpo', nameZh: '萬波島嶼紅茶'),
  ChainShopSeed(name: 'Truedan', nameZh: '珍煮丹'),
];

/// Seed the six default names only for a true new user (zero toppings).
/// Users who already have a catalog — including Joshua’s 11 — get nothing.
List<String> toppingsToSeedForUser(Iterable<String> existingNames) {
  if (existingNames.any((name) => name.trim().isNotEmpty)) {
    return const [];
  }
  return List<String>.from(newUserToppingSeeds);
}

bool isOtherToppingName(String name) =>
    name.trim().toLowerCase() == kOtherToppingName.toLowerCase();

bool isPopularToppingName(String name) {
  final n = name.trim().toLowerCase();
  return loggerPopularToppingNames.any((p) => p.toLowerCase() == n);
}

/// Extra = not in the five default top-row toppings (Boba stays default even if
/// `is_user_added`). `Other` and user-added toppings live below the divider.
bool isLoggerExtraTopping(ToppingRow topping) =>
    !isPopularToppingName(topping.name);

/// Ensure all five default toppings + Other exist in the user's catalog
/// without modifying or removing existing custom toppings.
List<String> toppingsToInsertForUser(Iterable<String> existingNames) {
  final existingLower = <String>{
    for (final name in existingNames)
      if (name.trim().isNotEmpty) name.trim().toLowerCase(),
  };
  final out = <String>[];
  for (final seed in newUserToppingSeeds) {
    if (!existingLower.contains(seed.toLowerCase())) {
      out.add(seed);
    }
  }
  if (!existingLower.contains(kOtherToppingName.toLowerCase())) {
    out.add(kOtherToppingName);
  }
  return out;
}

/// Persist Toppings grade only when at least one topping is selected.
LetterGrade? persistableToppingsRating({
  required bool hasSelectedToppings,
  LetterGrade? rating,
}) {
  return hasSelectedToppings ? rating : null;
}

/// Seed bilingual chain shops only for a true new user (zero shops).
/// Existing catalogs — including Joshua’s 18 — are left untouched.
List<ChainShopSeed> shopsToSeedForUser(Iterable<String> existingNames) {
  if (existingNames.any((name) => name.trim().isNotEmpty)) {
    return const [];
  }
  return List<ChainShopSeed>.from(newUserShopSeeds);
}

String formatTwd(num price) {
  if (price == price.roundToDouble()) {
    return 'NT\$ ${price.round()}';
  }
  return 'NT\$ ${price.toStringAsFixed(2)}';
}

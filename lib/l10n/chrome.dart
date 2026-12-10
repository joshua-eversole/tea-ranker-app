import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../data/social.dart';
import '../data/tea_types.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Looks up generated chrome, or the English fallback when delegates are absent
/// (widget tests that pump a bare [MaterialApp]).
String tr(
  BuildContext context,
  String Function(AppLocalizations l10n) pick,
  String fallback,
) {
  final l10n = AppLocalizations.of(context);
  if (l10n == null) return fallback;
  return pick(l10n);
}

/// Current app language from [AppLanguageScope], defaulting to mix.
AppLanguage appLanguageOf(BuildContext context) => AppLanguageScope.of(context);

class AppLanguageScope extends InheritedWidget {
  const AppLanguageScope({
    super.key,
    required this.language,
    required super.child,
  });

  final AppLanguage language;

  static AppLanguage of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AppLanguageScope>()
            ?.language ??
        AppLanguage.mix;
  }

  @override
  bool updateShouldNotify(AppLanguageScope oldWidget) =>
      language != oldWidget.language;
}

List<LocalizationsDelegate<dynamic>> get teaL10nDelegates =>
    AppLocalizations.localizationsDelegates;

List<Locale> get teaL10nLocales => AppLocalizations.supportedLocales;

String visitCountCopy(BuildContext context, int count) {
  return tr(
    context,
    (l) => l.visitCount(count),
    count == 1 ? '1 visit' : '$count visits',
  );
}

String dayCountCopy(BuildContext context, int count) {
  return tr(
    context,
    (l) => l.dayCount(count),
    count == 1 ? '1 day' : '$count days',
  );
}

String drinkTypeChromeLabel(BuildContext context, String? drinkType) {
  switch (drinkType) {
    case kDrinkTypeMilk:
      return tr(context, (l) => l.milkBased, kDrinkTypeMilk);
    case kDrinkTypeFruit:
      return tr(context, (l) => l.fruitBased, kDrinkTypeFruit);
    case kDrinkTypeTea:
      return tr(context, (l) => l.teaBased, kDrinkTypeTea);
    default:
      return drinkType ?? '—';
  }
}

String drinkTypeShortChrome(BuildContext context, String? drinkType) {
  if (drinkType == kDrinkTypeMilk) {
    return tr(context, (l) => l.milk, kMilkToggleLabel);
  }
  if (drinkType == kDrinkTypeFruit) {
    return tr(context, (l) => l.fruit, kFruitToggleLabel);
  }
  return tr(context, (l) => l.tea, kTeaToggleLabel);
}

String teaTypeWithLine(BuildContext context, {String? typeName, String? note}) {
  return teaTypeCardLine(
        typeName: typeName,
        note: note,
        formatWith: (labeled) =>
            tr(context, (l) => l.teaTypeWith(labeled), 'with $labeled'),
      ) ??
      '';
}

String drinksLoggedChrome(BuildContext context, int count) {
  return tr(
    context,
    (l) => l.drinksLogged(count),
    friendDrinksLoggedCopy(count),
  );
}

String favoriteDrinkLineChrome(BuildContext context, String drink) {
  return tr(
    context,
    (l) => l.favoriteDrinkLine(drink),
    '$kFavoriteDrinkLabel  $drink',
  );
}

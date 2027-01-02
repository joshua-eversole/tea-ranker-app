import 'package:flutter/material.dart';

import '../data/shop_brands.dart';
import '../data/tea_types.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import 'milk_fruit_icons.dart';
import 'wash_choice_tile.dart';

/// Cream/white Milk tile fill.
final kMilkToggleFill = Color.lerp(
  AppColors.cream,
  const Color(0xFFFFFFFF),
  0.55,
)!;

/// Citrus yellow-green Fruit tile fill.
final kFruitToggleFill = Color.lerp(
  AppColors.cream,
  const Color(0xFFC5E1A5),
  0.42,
)!;

/// Light wash for the milk icon (Home no-logo boba treatment).
final kMilkIconWash = Color.lerp(
  AppColors.cream,
  AppColors.seed,
  kHomeLogoCircleWashMix,
)!;

final kFruitIconWash = Color.lerp(
  AppColors.cream,
  const Color(0xFF9CCC65),
  kHomeLogoCircleWashMix,
)!;

class BaseToggles extends StatelessWidget {
  const BaseToggles({
    super.key,
    required this.milk,
    required this.fruit,
    required this.onMilk,
    required this.onFruit,
  });

  final bool milk;
  final bool fruit;
  final ValueChanged<bool> onMilk;
  final ValueChanged<bool> onFruit;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final showColors = AppearanceScope.showChipColorsOf(context);
    final milkFill = !showColors
        ? (milk ? tokens.accent : tokens.surfaceAlt)
        : (tokens.isDark
              ? Color.lerp(tokens.surfaceAlt, const Color(0xFFFFF8EE), 0.16)!
              : kMilkToggleFill);
    final fruitFill = !showColors
        ? (fruit ? tokens.accent : tokens.surfaceAlt)
        : (tokens.isDark
              ? Color.lerp(tokens.surfaceAlt, const Color(0xFFC5E1A5), 0.22)!
              : kFruitToggleFill);
    final milkLabel = !showColors
        ? (milk ? tokens.onAccent : tokens.ink)
        : (tokens.isDark ? tokens.ink : AppColors.boba);
    final fruitLabel = !showColors
        ? (fruit ? tokens.onAccent : tokens.ink)
        : (tokens.isDark ? tokens.ink : AppColors.boba);
    final milkIcon = !showColors
        ? (milk ? tokens.onAccent.withValues(alpha: 0.85) : tokens.muted)
        : (tokens.isDark
              ? const Color(0xFFEAD9C3)
              : kMilkIconWash);
    final fruitIcon = !showColors
        ? (fruit ? tokens.onAccent.withValues(alpha: 0.85) : tokens.muted)
        : (tokens.isDark
              ? const Color(0xFFC5E1A5)
              : kFruitIconWash);

    return Row(
      children: [
        Expanded(
          child: WashChoiceTile(
            label: tr(context, (l) => l.milk, kMilkToggleLabel),
            selected: milk,
            fill: milkFill,
            labelColor: milkLabel,
            onTap: () => onMilk(!milk),
            icon: MilkGlassIcon(
              color: milkIcon,
              pearlColor: milkFill,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: WashChoiceTile(
            label: tr(context, (l) => l.fruit, kFruitToggleLabel),
            selected: fruit,
            fill: fruitFill,
            labelColor: fruitLabel,
            onTap: () => onFruit(!fruit),
            icon: CitrusIcon(
              color: fruitIcon,
              pearlColor: fruitFill,
              size: 40,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme/tokens.dart';
import '../theme/topping_colors.dart';
import 'new_catalog_dialogs.dart';

class ToppingChip extends StatelessWidget {
  const ToppingChip({
    super.key,
    required this.label,
    this.colorHex,
    this.intensity,
    this.selected = false,
    this.compact = false,
    this.addNew = false,
    this.forceColor = false,
    this.onTap,
  });

  factory ToppingChip.fromRow(
    ToppingRow topping, {
    bool selected = false,
    bool compact = false,
    bool forceColor = false,
    VoidCallback? onTap,
  }) {
    return ToppingChip(
      label: topping.name,
      colorHex: topping.colorHex,
      intensity: topping.colorIntensity,
      selected: selected,
      compact: compact,
      forceColor: forceColor,
      onTap: onTap,
    );
  }

  factory ToppingChip.addNew({
    Key? key,
    VoidCallback? onTap,
    bool compact = false,
    String? label,
  }) {
    return ToppingChip.outlinedAction(
      key: key,
      label: label ?? kAddNewChipLabel,
      compact: compact,
      onTap: onTap,
    );
  }

  /// White fill, bold boba label, boba/black border — Add new and Show more.
  factory ToppingChip.outlinedAction({
    Key? key,
    required String label,
    VoidCallback? onTap,
    bool compact = false,
  }) {
    return ToppingChip(
      key: key,
      label: label,
      colorHex: kAddNewChipHex,
      intensity: kToppingDefaultIntensity,
      compact: compact,
      addNew: true,
      onTap: onTap,
    );
  }

  factory ToppingChip.greyAction({
    required String label,
    VoidCallback? onTap,
    Key? key,
  }) {
    return ToppingChip(
      key: key,
      label: label,
      colorHex: kOtherToppingHex,
      intensity: kToppingDefaultIntensity,
      onTap: onTap,
    );
  }

  final String label;
  final String? colorHex;
  final int? intensity;
  final bool selected;
  final bool compact;
  final bool addNew;
  final bool forceColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final showColors = forceColor || AppearanceScope.showChipColorsOf(context);
    final Color fill;
    final Color onFill;
    final BorderSide side;

    if (addNew) {
      fill = tokens.isDark ? tokens.surface : toppingFill(
        colorHex: colorHex,
        intensity: intensity,
      );
      onFill = tokens.isDark ? tokens.ink : AppColors.boba;
      side = BorderSide(
        color: tokens.isDark ? tokens.accent : AppColors.boba,
        width: 1.5,
      );
    } else if (!showColors) {
      fill = selected ? tokens.accent : tokens.surfaceAlt;
      onFill = selected ? tokens.onAccent : tokens.ink;
      side = selected
          ? BorderSide(color: tokens.accent, width: 1.5)
          : BorderSide(color: tokens.borderColor);
    } else {
      fill = toppingFill(colorHex: colorHex, intensity: intensity);
      onFill = toppingLabelColor(fill);
      side = selected
          ? BorderSide(color: onFill, width: 2)
          : BorderSide(color: fill.withValues(alpha: 0.01));
    }

    final pad = compact
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    final textStyle = TextStyle(
      color: onFill,
      fontSize: compact ? 12 : 14,
      fontWeight: addNew
          ? FontWeight.w700
          : (selected ? FontWeight.w600 : FontWeight.w400),
    );

    final pill = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: pad,
      decoration: ShapeDecoration(
        color: fill,
        shape: StadiumBorder(side: side),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected && !addNew) ...[
            Icon(Icons.check, size: compact ? 14 : 16, color: onFill),
            const SizedBox(width: 4),
          ],
          Text(label, style: textStyle),
        ],
      ),
    );

    // Shrink-wrap so Wrap can put several chips on one row. Do not expand
    // to the Wrap's max width (Center / loose Align would stack one per line).
    final sized = onTap == null
        ? pill
        : Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              customBorder: const StadiumBorder(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppLayout.minTap),
                child: Align(
                  alignment: Alignment.center,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: pill,
                ),
              ),
            ),
          );

    return Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: sized,
    );
  }
}

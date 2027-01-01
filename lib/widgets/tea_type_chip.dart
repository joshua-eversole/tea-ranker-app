import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/shop_brands.dart';
import '../data/tea_types.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import '../theme/topping_colors.dart';
import 'milk_fruit_icons.dart';
import 'topping_chip.dart';
import 'wash_choice_tile.dart';

Color teaTypeTileFill(TeaTypeRow row) {
  final intensity = isPrimaryTeaTypeName(row.name)
      ? kTeaTypePrimaryIntensity
      : row.colorIntensity;
  return toppingFill(
    colorHex: effectiveTeaTypeColorHex(row),
    intensity: intensity,
  );
}

Color teaTypeLeafWash(TeaTypeRow row) {
  return Color.lerp(
    AppColors.cream,
    colorFromHex(effectiveTeaTypeColorHex(row)),
    kHomeLogoCircleWashMix,
  )!;
}

/// Row 1: Black / Green / Oolong as three Milk/Fruit-style tiles with a leaf.
class TeaTypePrimaryRow extends StatelessWidget {
  const TeaTypePrimaryRow({
    super.key,
    required this.types,
    required this.selectedId,
    required this.onToggle,
  });

  final List<TeaTypeRow> types;
  final String? selectedId;
  final ValueChanged<TeaTypeRow> onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < types.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _PrimaryTypeTile(
              type: types[i],
              selected: selectedId == types[i].id,
              onTap: () => onToggle(types[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PrimaryTypeTile extends StatelessWidget {
  const _PrimaryTypeTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final TeaTypeRow type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final showColors = AppearanceScope.showChipColorsOf(context);
    final fill = showColors
        ? teaTypeTileFill(type)
        : (selected ? tokens.accent : tokens.surfaceAlt);
    final labelColor = showColors
        ? toppingLabelColor(fill)
        : (selected ? tokens.onAccent : tokens.ink);
    final leafColor = showColors
        ? teaTypeLeafWash(type)
        : (selected ? tokens.onAccent.withValues(alpha: 0.85) : tokens.muted);
    return WashChoiceTile(
      label: type.name,
      selected: selected,
      fill: fill,
      labelColor: labelColor,
      onTap: onTap,
      icon: TwoTeaLeavesIcon(
        color: leafColor,
        pearlColor: fill,
        size: 40,
      ),
    );
  }
}

/// Row 2: topping-sized chips, horizontal scroll, no wrap, no icons.
class TeaTypeSecondaryScroller extends StatelessWidget {
  const TeaTypeSecondaryScroller({
    super.key,
    required this.types,
    required this.selectedId,
    required this.onToggle,
    this.onAddNew,
  });

  final List<TeaTypeRow> types;
  final String? selectedId;
  final ValueChanged<TeaTypeRow> onToggle;
  final VoidCallback? onAddNew;

  @override
  Widget build(BuildContext context) {
    if (types.isEmpty && onAddNew == null) return const SizedBox.shrink();
    return SizedBox(
      height: AppLayout.minTap,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < types.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              ToppingChip(
                label: types[i].name,
                colorHex: effectiveTeaTypeColorHex(types[i]),
                intensity: types[i].colorIntensity,
                selected: selectedId == types[i].id,
                onTap: () => onToggle(types[i]),
              ),
            ],
            if (onAddNew != null) ...[
              if (types.isNotEmpty) const SizedBox(width: 8),
              ToppingChip.addNew(
                onTap: onAddNew,
                label: tr(context, (l) => l.addNew, 'Add new +'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Same `with {Type} Tea` / `with {Type} Tea - {note}` line on shop visits, friend’s last 3, hangout drink.
class TeaTypeVisitLine extends StatelessWidget {
  const TeaTypeVisitLine({super.key, required this.drink});

  final DrinkEntryRow drink;

  @override
  Widget build(BuildContext context) {
    final line = teaTypeWithLine(
      context,
      typeName: drink.teaType?.name,
      note: drink.teaTypeNote,
    );
    if (line.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        line,
        style: TextStyle(color: TeaThemeTokens.of(context).muted, fontSize: 13),
      ),
    );
  }
}

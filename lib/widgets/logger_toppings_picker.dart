import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/toppings_layout.dart';
import '../theme/tokens.dart';
import 'new_catalog_dialogs.dart';
import 'topping_chip.dart';

double measureLoggerChipWidth({
  required BuildContext context,
  required String label,
  required bool selected,
  required bool addNew,
  bool compact = false,
}) {
  final style = TextStyle(
    fontFamily: DefaultTextStyle.of(context).style.fontFamily,
    fontSize: compact ? 12 : 14,
    fontWeight: addNew
        ? FontWeight.w700
        : (selected ? FontWeight.w600 : FontWeight.w400),
  );
  final painter = TextPainter(
    text: TextSpan(text: label, style: style),
    maxLines: 1,
    textDirection: Directionality.of(context),
  )..layout();
  var width = painter.width + (compact ? 20 : 24);
  if (selected && !addNew) {
    width += (compact ? 14 : 16) + 4;
  }
  return width;
}

class LoggerToppingsPicker extends StatefulWidget {
  const LoggerToppingsPicker({
    super.key,
    required this.catalog,
    required this.selectedIds,
    required this.joinCounts,
    required this.onToggle,
    required this.onAddNew,
  });

  final List<ToppingRow> catalog;
  final Set<String> selectedIds;
  final Map<String, int> joinCounts;
  final ValueChanged<ToppingRow> onToggle;
  final VoidCallback onAddNew;

  @override
  State<LoggerToppingsPicker> createState() => _LoggerToppingsPickerState();
}

class _LoggerToppingsPickerState extends State<LoggerToppingsPicker> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final popular = popularToppingsPresent(widget.catalog);
    final extras = extraToppingsRanked(
      catalog: widget.catalog,
      joinCounts: widget.joinCounts,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: kLoggerChipSpacing,
          runSpacing: kLoggerChipSpacing,
          children: [
            for (final topping in popular)
              ToppingChip.fromRow(
                topping,
                selected: widget.selectedIds.contains(topping.id),
                onTap: () => widget.onToggle(topping),
              ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Divider(height: 1, color: AppColors.seed),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            return _extrasBlock(
              context: context,
              extras: extras,
              maxWidth: constraints.maxWidth,
            );
          },
        ),
      ],
    );
  }

  Widget _extrasBlock({
    required BuildContext context,
    required List<ToppingRow> extras,
    required double maxWidth,
  }) {
    final addNew = ToppingChip.addNew(
      key: const ValueKey('topping-add-new'),
      onTap: widget.onAddNew,
    );
    if (_expanded) {
      return Wrap(
        spacing: kLoggerChipSpacing,
        runSpacing: kLoggerChipSpacing,
        children: [
          for (final topping in extras) _extraChip(topping),
          addNew,
        ],
      );
    }

    final extraWidths = [
      for (final topping in extras)
        measureLoggerChipWidth(
          context: context,
          label: topping.name,
          selected: widget.selectedIds.contains(topping.id),
          addNew: false,
        ),
    ];
    final showMoreWidth = measureLoggerChipWidth(
      context: context,
      label: kShowMoreChipLabel,
      selected: false,
      addNew: false,
    );
    final addNewWidth = measureLoggerChipWidth(
      context: context,
      label: kAddNewChipLabel,
      selected: false,
      addNew: true,
    );
    final pack = packLoggerExtras(
      widths: extraWidths,
      maxWidth: maxWidth,
      showMoreWidth: showMoreWidth,
      addNewWidth: addNewWidth,
    );

    final hiddenSelected = extras.asMap().entries.any(
      (entry) =>
          widget.selectedIds.contains(entry.value.id) &&
          !pack.visible.contains(entry.key),
    );
    if (hiddenSelected) {
      return Wrap(
        spacing: kLoggerChipSpacing,
        runSpacing: kLoggerChipSpacing,
        children: [
          for (final topping in extras) _extraChip(topping),
          addNew,
        ],
      );
    }

    Widget chipAt(int index) => _extraChip(extras[index]);

    if (!pack.overflow && pack.line2.isEmpty) {
      return Wrap(
        spacing: kLoggerChipSpacing,
        runSpacing: kLoggerChipSpacing,
        children: [
          for (final i in pack.line1) chipAt(i),
          addNew,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pack.line1.isNotEmpty)
          Wrap(
            spacing: kLoggerChipSpacing,
            runSpacing: kLoggerChipSpacing,
            children: [for (final i in pack.line1) chipAt(i)],
          ),
        if (pack.line1.isNotEmpty) const SizedBox(height: kLoggerChipSpacing),
        Wrap(
          spacing: kLoggerChipSpacing,
          runSpacing: kLoggerChipSpacing,
          children: [
            for (final i in pack.line2) chipAt(i),
            if (pack.overflow)
              ToppingChip.greyAction(
                key: const ValueKey('topping-show-more'),
                label: kShowMoreChipLabel,
                onTap: () => setState(() => _expanded = true),
              ),
            addNew,
          ],
        ),
      ],
    );
  }

  Widget _extraChip(ToppingRow topping) {
    return ToppingChip.fromRow(
      topping,
      selected: widget.selectedIds.contains(topping.id),
      onTap: () => widget.onToggle(topping),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/toppings_layout.dart';
import '../l10n/chrome.dart';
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
    this.lastUsedAt = const {},
    this.joinCounts = const {},
    required this.onToggle,
    required this.onAddNew,
  });

  final List<ToppingRow> catalog;
  final Set<String> selectedIds;
  final Map<String, DateTime> lastUsedAt;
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
      lastUsedAt: widget.lastUsedAt,
      joinCounts: widget.joinCounts,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (popular.isNotEmpty)
          SizedBox(
            height: AppLayout.minTap,
            child: SingleChildScrollView(
              key: const ValueKey('logger-default-toppings-row'),
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < popular.length; i++) ...[
                    if (i > 0) const SizedBox(width: kLoggerChipSpacing),
                    ToppingChip.fromRow(
                      popular[i],
                      selected: widget.selectedIds.contains(popular[i].id),
                      onTap: () => widget.onToggle(popular[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Divider(
            height: 1,
            color: TeaThemeTokens.of(context).borderColor,
          ),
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
    final extraWidths = [
      for (final topping in extras)
        measureLoggerChipWidth(
          context: context,
          label: topping.name,
          selected: widget.selectedIds.contains(topping.id),
          addNew: false,
        ),
    ];
    final pack = packLoggerExtras(widths: extraWidths, maxWidth: maxWidth);
    final showToggle = pack.overflow;
    final showAll = _expanded || !showToggle;

    Widget chipAt(int index) => _extraChip(extras[index]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAll)
          Wrap(
            spacing: kLoggerChipSpacing,
            runSpacing: kLoggerChipSpacing,
            children: [for (final topping in extras) _extraChip(topping)],
          )
        else ...[
          if (pack.line1.isNotEmpty)
            Wrap(
              spacing: kLoggerChipSpacing,
              runSpacing: kLoggerChipSpacing,
              children: [for (final i in pack.line1) chipAt(i)],
            ),
          if (pack.line1.isNotEmpty && pack.line2.isNotEmpty)
            const SizedBox(height: kLoggerChipSpacing),
          if (pack.line2.isNotEmpty)
            Wrap(
              spacing: kLoggerChipSpacing,
              runSpacing: kLoggerChipSpacing,
              children: [for (final i in pack.line2) chipAt(i)],
            ),
        ],
        if (extras.isNotEmpty) const SizedBox(height: kLoggerChipSpacing),
        _extrasActionRow(showToggle: showToggle),
      ],
    );
  }

  Widget _extrasActionRow({required bool showToggle}) {
    final addNew = ToppingChip.addNew(
      key: const ValueKey('topping-add-new'),
      onTap: widget.onAddNew,
      label: tr(context, (l) => l.addNew, kAddNewChipLabel),
    );
    if (!showToggle) {
      return Row(children: [const Spacer(), addNew]);
    }
    return Row(
      children: [
        Flexible(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ToppingChip.outlinedAction(
                key: ValueKey(
                  _expanded ? 'topping-show-less' : 'topping-show-more',
                ),
                label: _expanded
                    ? tr(context, (l) => l.showLess, kShowLessChipLabel)
                    : tr(context, (l) => l.showMore, kShowMoreChipLabel),
                onTap: () => setState(() => _expanded = !_expanded),
              ),
            ),
          ),
        ),
        const SizedBox(width: kLoggerChipSpacing),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: addNew,
            ),
          ),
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

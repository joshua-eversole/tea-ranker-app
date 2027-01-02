import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/models.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import 'drink_visit_facts.dart';
import 'grade_circle.dart';
import 'tea_type_chip.dart';
import 'topping_chip.dart';
import 'with_companions_line.dart';

const kVisitEditTooltip = 'Edit';
const kVisitDeleteTooltip = 'Delete';

/// `{Drink name} @ {shop line name}` when a shop is set.
String drinkOverviewHeadline(DrinkEntryRow drink, [AppLanguage? language]) {
  final shop = drink.shop;
  if (shop == null) return drink.teaName;
  final line = shopLineName(shop, language ?? AppLanguage.mix).trim();
  if (line.isEmpty) return drink.teaName;
  return '${drink.teaName} @ $line';
}

Future<void> showDrinkVisitOverview({
  required BuildContext context,
  required DrinkEntryRow drink,
  required VoidCallback onEdit,
  required Future<void> Function() onDelete,
}) {
  final tokens = TeaThemeTokens.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surface,
    barrierColor: tokens.ink.withValues(alpha: 0.35),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(tokens.cardRadius),
      ),
    ),
    builder: (context) {
      return DrinkVisitOverview(
        drink: drink,
        onEdit: () {
          Navigator.pop(context);
          onEdit();
        },
        onDelete: () async {
          Navigator.pop(context);
          await onDelete();
        },
        onTapLinked: (c) {
          Navigator.pop(context);
          context.push('/social/friends/${c.userId}/drinks/${c.peerDrinkId}');
        },
      );
    },
  );
}

class DrinkVisitOverview extends StatelessWidget {
  const DrinkVisitOverview({
    super.key,
    required this.drink,
    required this.onEdit,
    required this.onDelete,
    this.onTapLinked,
  });

  final DrinkEntryRow drink;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;
  final void Function(DrinkCompanionView companion)? onTapLinked;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final letter = drink.letter?.letter ?? '—';
    final notes = drink.notes?.trim();
    final shop = drink.shop == null
        ? ''
        : shopLineName(drink.shop!, appLanguageOf(context)).trim();
    final date = DateFormat.yMMMd().format(drink.loggedAt);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.borderColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: AppLayout.minTap,
                        height: AppLayout.minTap,
                        child: IconButton(
                          tooltip: tr(context, (l) => l.edit, kVisitEditTooltip),
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ),
                      SizedBox(
                        width: AppLayout.minTap,
                        height: AppLayout.minTap,
                        child: IconButton(
                          tooltip: tr(context, (l) => l.delete, kVisitDeleteTooltip),
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (drink.letter != null)
                  GradeCircle(mark: letter, size: AppLayout.overviewGradeSize)
                else
                  const GradeOrDash(
                    band: null,
                    size: AppLayout.overviewGradeSize,
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: drink.teaName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: tokens.ink,
                              ),
                            ),
                            if (shop.isNotEmpty)
                              TextSpan(
                                text: ' @ $shop',
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  color: tokens.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      DrinkIconFact(
                        icon: Icons.calendar_today_outlined,
                        text: date,
                      ),
                      TeaTypeVisitLine(drink: drink),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DrinkVisitFacts(
              drink: drink,
              showDate: false,
              spacious: true,
              includePriceAndBase: true,
              singleRow: true,
            ),
            if (drink.companions.isNotEmpty)
              WithCompanionsLine(
                companions: drink.companions,
                onTapLinked: onTapLinked,
              ),
            if (drink.toppings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in drink.toppings) ToppingChip.fromRow(t),
                ],
              ),
            ],
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.borderColor),
                ),
                child: Text(
                  notes,
                  style: TextStyle(color: tokens.ink, height: 1.35),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

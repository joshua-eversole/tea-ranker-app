import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/shop_brands.dart';
import '../data/tea_repository.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import '../theme/topping_colors.dart';
import '../grading/grade.dart';
import '../widgets/drink_visit_facts.dart';
import '../widgets/drink_visit_overview.dart';
import '../widgets/grade_circle.dart';
import '../widgets/grade_wash_surface.dart';
import '../widgets/logo_color_picker.dart';
import '../widgets/shop_logo_circle.dart';
import '../widgets/shop_name_text.dart';
import '../widgets/tea_type_chip.dart';
import '../widgets/topping_chip.dart';
import '../widgets/with_companions_line.dart';
import 'home_screen.dart';

const kDeleteVisitConfirmMessage = 'Are you sure you want to delete this?';

Future<bool> confirmDeleteVisit(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(tr(context, (l) => l.deleteVisit, 'Delete visit')),
        content: Text(
          tr(context, (l) => l.deleteVisitConfirm, kDeleteVisitConfirmMessage),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, (l) => l.cancel, 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, (l) => l.delete, 'Delete')),
          ),
        ],
      );
    },
  );
  return result == true;
}

enum ShopDetailPhase { loading, error, empty, ready }

/// Pop Home only after a successful load that shows this shop has zero drinks.
ShopDetailPhase shopDetailPhase({
  required bool loading,
  required Object? loadError,
  required bool hasProfile,
  required bool hasDrinks,
}) {
  if (loadError != null) return ShopDetailPhase.error;
  if (!hasProfile || (loading && !hasDrinks)) {
    return ShopDetailPhase.loading;
  }
  if (!hasDrinks) return ShopDetailPhase.empty;
  return ShopDetailPhase.ready;
}

class ShopDetailScreen extends StatefulWidget {
  const ShopDetailScreen({super.key, required this.repo, required this.shopId});

  final TeaRepository repo;
  final String shopId;

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  Future<void> _openChromeSheet(ShopRow shop) async {
    final result = await showShopChromeSheet(
      context: context,
      shop: shop,
      brand: widget.repo.brandFor(shop),
    );
    if (result == null || !mounted) return;
    try {
      await widget.repo.updateShopNames(
        shopId: shop.id,
        name: result.name,
        nameZh: result.nameZh,
      );
      if (!mounted) return;
      final latest = widget.repo.feedItem(shop.id)?.shop ?? shop;
      await widget.repo.saveShopBrandSettings(
        shop: latest,
        bytes: result.bytes,
        contentType: result.contentType,
        paletteHex: result.paletteHex,
        selectedHex: result.selectedHex,
        tintHome: result.tintHome,
        tintStrength: result.tintStrength,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              (l) => l.saveShopFailed,
              'Couldn’t save shop settings. $kShopLogosSqlHint',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _editNotes(ShopRow shop) async {
    final notes = TextEditingController(text: shop.notes ?? '');
    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(tr(context, (l) => l.shopNotes, kShopNotesTitle)),
            content: TextField(
              controller: notes,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: tr(context, (l) => l.addShopNotes, kAddShopNotesHint),
                alignLabelWithHint: true,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(tr(context, (l) => l.cancel, 'Cancel')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(tr(context, (l) => l.save, 'Save')),
              ),
            ],
          );
        },
      );
      if (saved != true || !mounted) return;
      await widget.repo.updateShopNotes(shopId: shop.id, notes: notes.text);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              (l) => l.saveNotesFailed,
              'Couldn’t save shop notes. Paste supabase/zh_only_shops_and_profile_defaults.sql in the Supabase SQL editor.',
            ),
          ),
        ),
      );
    } finally {
      notes.dispose();
    }
  }

  Future<void> _editVisit(DrinkEntryRow drink) async {
    await context.push('/log/${drink.id}');
  }

  Future<void> _deleteVisit(DrinkEntryRow drink) async {
    try {
      await widget.repo.deleteDrink(drink.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, (l) => l.deleteVisitFailed, 'Couldn’t delete that visit.'),
          ),
        ),
      );
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repo,
      builder: (context, _) {
        final item = widget.repo.feedItem(widget.shopId);
        final drinks = widget.repo.drinksForShop(widget.shopId);
        final hasDrinks = item != null && drinks.isNotEmpty;
        final phase = shopDetailPhase(
          loading: widget.repo.loading,
          loadError: widget.repo.loadError,
          hasProfile: widget.repo.profile != null,
          hasDrinks: hasDrinks,
        );

        switch (phase) {
          case ShopDetailPhase.error:
            return HomeLoadError(onRetry: widget.repo.refresh);
          case ShopDetailPhase.loading:
            return const HomeLoadSkeleton();
          case ShopDetailPhase.empty:
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) context.go('/');
            });
            return const SizedBox.shrink();
          case ShopDetailPhase.ready:
            break;
        }
        final feed = item!;
        final brand = widget.repo.brandFor(feed.shop);
        final tokens = TeaThemeTokens.of(context);
        final pageWash = tokens.adaptWash(
          shopDetailsPageWash(brand: brand, band: feed.band),
          sourceHue: brand?.selectedHex != null
              ? colorFromHex(brand!.selectedHex)
              : (feed.band == null ? null : colorsForMark(feed.band!.label).$1),
        );
        return ColoredBox(
          color: pageWash,
          child: SafeArea(
            child: Column(
              children: [
                // Hero header + Shop Notes on the left, large Shop Logo spanning
                // both on the right.
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Material(
                                  color: tokens.surface.withValues(
                                    alpha: tokens.isDark ? 0.65 : 0.82,
                                  ),
                                  shape: const CircleBorder(),
                                  clipBehavior: Clip.antiAlias,
                                  child: IconButton(
                                    onPressed: () {
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.go('/');
                                      }
                                    },
                                    icon: Icon(
                                      Icons.arrow_back_rounded,
                                      color: tokens.ink,
                                      size: 20,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 38,
                                      minHeight: 38,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ShopNameText(
                                        shop: feed.shop,
                                        nameStyle: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        visitCountCopy(
                                          context,
                                          feed.visitCount,
                                        ),
                                        style: TextStyle(
                                          color: tokens.muted,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Material(
                                  color: tokens.surface.withValues(
                                    alpha: tokens.isDark ? 0.65 : 0.82,
                                  ),
                                  shape: const CircleBorder(),
                                  clipBehavior: Clip.antiAlias,
                                  child: IconButton(
                                    tooltip: tr(
                                      context,
                                      (l) => l.editShop,
                                      kEditShopTooltip,
                                    ),
                                    onPressed: () =>
                                        _openChromeSheet(feed.shop),
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      color: tokens.ink,
                                      size: 18,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 36,
                                      minHeight: 36,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: ShopNotesBlock(
                                notes: feed.shop.notes,
                                onTap: () => _editNotes(feed.shop),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(3.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tokens.surface.withValues(alpha: 0.9),
                          boxShadow: [
                            BoxShadow(
                              color: tokens.shadowColor,
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ShopLogoCircle(
                          size: 104,
                          band: feed.band,
                          brand: brand,
                          logoUrl: widget.repo.publicLogoUrl(brand),
                          showGradeMark: true,
                          onTap: () => _openChromeSheet(feed.shop),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    children: [
                      for (final drink in drinks) ...[
                        DrinkVisitCard(
                          drink: drink,
                          onEdit: () => _editVisit(drink),
                          onDelete: () => _deleteVisit(drink),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ShopNotesBlock extends StatelessWidget {
  const ShopNotesBlock({super.key, required this.notes, required this.onTap});

  final String? notes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final text = notes?.trim();
    final empty = text == null || text.isEmpty;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: tokens.borderColor),
    );
    return Material(
      color: tokens.surface.withValues(alpha: tokens.isDark ? 0.55 : 0.72),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  size: 18,
                  color: tokens.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    empty
                        ? tr(context, (l) => l.addShopNotes, kAddShopNotesHint)
                        : text,
                    style: TextStyle(
                      color: tokens.muted,
                      fontSize: 13,
                      fontStyle: empty ? FontStyle.italic : FontStyle.normal,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DrinkVisitCard extends StatelessWidget {
  const DrinkVisitCard({
    super.key,
    required this.drink,
    required this.onEdit,
    required this.onDelete,
  });

  final DrinkEntryRow drink;
  final VoidCallback onEdit;
  final Future<void> Function() onDelete;

  Future<bool> _confirmAndDelete(BuildContext context) async {
    final ok = await confirmDeleteVisit(context);
    if (!ok) return false;
    try {
      await onDelete();
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final letter = drink.letter?.letter ?? '—';
    final hasRightColumn =
        drink.companions.isNotEmpty || drink.toppings.isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: Dismissible(
        key: ValueKey('visit-${drink.id}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => _confirmAndDelete(context),
        background: const ColoredBox(
          color: AppColors.gradeD,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.delete_outline, color: Colors.white),
            ),
          ),
        ),
        child: GradeWashSurface(
          mark: drink.letter?.letter,
          onTap: () {
            showDrinkVisitOverview(
              context: context,
              drink: drink,
              onEdit: onEdit,
              onDelete: () => _confirmAndDelete(context),
            );
          },
          onLongPress: onEdit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (drink.letter != null)
                  GradeCircle(mark: letter, size: 40)
                else
                  const GradeOrDash(band: null, size: 40),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        drink.teaName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: tokens.ink,
                          height: 1.2,
                        ),
                      ),
                      TeaTypeVisitLine(drink: drink),
                      const SizedBox(height: 4),
                      DrinkVisitFacts(drink: drink, compact: true),
                    ],
                  ),
                ),
                if (hasRightColumn) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 132),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (drink.companions.isNotEmpty)
                          WithCompanionsLine(
                            companions: drink.companions,
                            compact: true,
                            alignment: WrapAlignment.end,
                            onTapLinked: (c) => context.push(
                              '/social/friends/${c.userId}/drinks/${c.peerDrinkId}',
                            ),
                          ),
                        if (drink.companions.isNotEmpty &&
                            drink.toppings.isNotEmpty)
                          const SizedBox(height: 4),
                        if (drink.toppings.isNotEmpty)
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              for (final t in drink.toppings)
                                ToppingChip.fromRow(t, compact: true),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

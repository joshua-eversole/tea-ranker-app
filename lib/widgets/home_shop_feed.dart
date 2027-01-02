import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/shop_brands.dart';
import '../grading/grade.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import 'grade_circle.dart';
import 'shop_logo_circle.dart';

/// Segmented List vs Logo-grid pill toggle next to the Home “Shops” heading.
class HomeFeedLayoutToggle extends StatelessWidget {
  const HomeFeedLayoutToggle({
    super.key,
    required this.layout,
    required this.onChanged,
  });

  final HomeFeedLayout layout;
  final ValueChanged<HomeFeedLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadii.chip),
        border: Border.all(color: tokens.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FeedLayoutIcon(
            key: const ValueKey('home-feed-list'),
            icon: Icons.view_list_rounded,
            tooltip: tr(context, (l) => l.rowList, kHomeFeedListTooltip),
            selected: layout == HomeFeedLayout.list,
            onTap: () => onChanged(HomeFeedLayout.list),
          ),
          _FeedLayoutIcon(
            key: const ValueKey('home-feed-grid'),
            icon: Icons.grid_view_rounded,
            tooltip: tr(context, (l) => l.logoGrid, kHomeFeedGridTooltip),
            selected: layout == HomeFeedLayout.grid,
            onTap: () => onChanged(HomeFeedLayout.grid),
          ),
        ],
      ),
    );
  }
}

class _FeedLayoutIcon extends StatelessWidget {
  const _FeedLayoutIcon({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? tokens.surface : Colors.transparent,
        elevation: selected ? 1 : 0,
        shadowColor: tokens.shadowColor,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            width: 38,
            height: 32,
            child: Icon(
              icon,
              size: 19,
              color: selected ? tokens.ink : tokens.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Grid cell: framed wash card with ringed cover-cropped logo, visit count,
/// and overall grade. No shop name.
class HomeShopGridTile extends StatelessWidget {
  const HomeShopGridTile({
    super.key,
    required this.item,
    required this.onTap,
    this.brand,
    this.logoUrl,
  });

  final ShopFeedItem item;
  final VoidCallback onTap;
  final ShopBrand? brand;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final rawWash =
        homeRowWash(brand: brand, gradeMark: item.band?.label) ??
        gradeWash(item.band?.label);
    final adaptedWash = tokens.adaptWash(rawWash, sourceHue: rawWash);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.cardRadius),
      side: BorderSide(color: tokens.borderColor, width: tokens.borderWidth),
    );

    return Material(
      color: adaptedWash,
      elevation: tokens.cardElevation,
      shadowColor: tokens.shadowColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.surface.withValues(alpha: 0.88),
                  boxShadow: [
                    BoxShadow(
                      color: tokens.shadowColor,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ShopLogoCircle(
                  size: kHomeGridLogoSize,
                  band: item.band,
                  brand: brand,
                  logoUrl: logoUrl,
                  showBobaIcon: true,
                  fill: homeLogoCircleFill(item.band?.label),
                  iconColor: rawWash,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface.withValues(
                          alpha: tokens.isDark ? 0.65 : 0.82,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                        border: Border.all(color: tokens.borderColor),
                      ),
                      child: Text(
                        visitCountCopy(context, item.visitCount),
                        style: TextStyle(
                          color: tokens.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GradeOrDash(band: item.band, size: 34),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

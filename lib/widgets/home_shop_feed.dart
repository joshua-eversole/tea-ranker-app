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

/// Grid cell: circular cover-cropped logo medallion with a compact grade circle
/// perched half-off the upper-right edge and a small visit-count pill on the
/// bottom-right. No shop name.
class HomeShopGridTile extends StatelessWidget {
  const HomeShopGridTile({
    super.key,
    required this.item,
    required this.onTap,
    this.brand,
    this.logoUrl,
    this.logoSize = kHomeGridLogoSize,
  });

  final ShopFeedItem item;
  final VoidCallback onTap;
  final ShopBrand? brand;
  final String? logoUrl;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final rawWash =
        homeRowWash(brand: brand, gradeMark: item.band?.label) ??
        gradeWash(item.band?.label);
    final gradeSize = (logoSize * 0.30).clamp(26.0, 32.0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 8, 8),
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Circular Logo Medallion
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tokens.surface,
                    border: Border.all(
                      color: tokens.borderColor,
                      width: tokens.borderWidth,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: tokens.shadowColor,
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ShopLogoCircle(
                    size: logoSize,
                    band: item.band,
                    brand: brand,
                    logoUrl: logoUrl,
                    showBobaIcon: true,
                    fill: homeLogoCircleFill(item.band?.label),
                    iconColor: rawWash,
                  ),
                ),

                // Smaller grade circle half-off the upper-right side
                Positioned(
                  top: -2,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.canvas,
                      boxShadow: [
                        BoxShadow(
                          color: tokens.shadowColor,
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: GradeOrDash(band: item.band, size: gradeSize),
                  ),
                ),

                // Visit count pill tucked on the bottom-right
                Positioned(
                  bottom: -4,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.surface,
                      borderRadius: BorderRadius.circular(AppRadii.chip),
                      border: Border.all(color: tokens.borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: tokens.shadowColor,
                          blurRadius: 5,
                          offset: const Offset(0, 1.5),
                        ),
                      ],
                    ),
                    child: Text(
                      visitCountCopy(context, item.visitCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.ink,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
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

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/shop_brands.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import 'grade_circle.dart';
import 'shop_logo_circle.dart';

/// List vs logo-grid control next to the Home “Shops” heading.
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
    return Row(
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
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: AppLayout.minTap,
        minHeight: AppLayout.minTap,
      ),
      icon: Icon(icon, color: selected ? tokens.accent : tokens.muted),
    );
  }
}

/// Grid cell: cover-cropped logo, visit count, overall grade. No shop name.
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
    final wash = homeRowWash(brand: brand, gradeMark: item.band?.label);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShopLogoCircle(
                size: kHomeGridLogoSize,
                band: item.band,
                brand: brand,
                logoUrl: logoUrl,
                showBobaIcon: true,
                fill: homeLogoCircleFill(item.band?.label),
                iconColor: wash,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      visitCountCopy(context, item.visitCount),
                      style: TextStyle(color: TeaThemeTokens.of(context).muted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GradeOrDash(band: item.band, size: 36),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

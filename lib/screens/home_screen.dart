import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/shop_brands.dart';
import '../data/tea_repository.dart';
import '../grading/grade.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import '../widgets/boba_cup_icon.dart';
import '../widgets/grade_circle.dart';
import '../widgets/grade_wash_surface.dart';
import '../widgets/home_shop_feed.dart';
import '../widgets/shop_logo_circle.dart';
import '../widgets/shop_name_text.dart';
import '../widgets/tea_skeleton.dart';

/// Shown with skeleton shop cards until the first successful Home fetch.
const kHomeLoadingCopy = 'Loading your log…';

enum HomePhase { loading, error, empty, ready }

enum HomeShopSort { recent, topRated, mostVisited }

/// Empty copy only after a successful fetch with zero drinks.
HomePhase homePhase({
  required bool loading,
  required Object? loadError,
  required bool hasProfile,
  required bool hasDrinks,
}) {
  if (loadError != null) return HomePhase.error;
  if (!hasProfile || (loading && !hasDrinks)) {
    return HomePhase.loading;
  }
  if (!hasDrinks) return HomePhase.empty;
  return HomePhase.ready;
}

/// Pure sort helper for the Home shop feed.
List<ShopFeedItem> sortHomeShopFeed(
  List<ShopFeedItem> items,
  HomeShopSort sort,
) {
  final copy = List<ShopFeedItem>.from(items);
  switch (sort) {
    case HomeShopSort.recent:
      copy.sort((a, b) => b.lastLoggedAt.compareTo(a.lastLoggedAt));
    case HomeShopSort.topRated:
      copy.sort((a, b) {
        final byGrade = b.averageGrade.compareTo(a.averageGrade);
        if (byGrade != 0) return byGrade;
        return b.lastLoggedAt.compareTo(a.lastLoggedAt);
      });
    case HomeShopSort.mostVisited:
      copy.sort((a, b) {
        final byVisits = b.visitCount.compareTo(a.visitCount);
        if (byVisits != 0) return byVisits;
        return b.lastLoggedAt.compareTo(a.lastLoggedAt);
      });
  }
  return copy;
}

/// Overall average grade band across all graded entries in a profile.
AggregateBand? overallAverageBand(Iterable<DrinkEntryRow> entries) {
  var sum = 0.0;
  var count = 0;
  for (final e in entries) {
    final g = e.grade;
    if (g != null) {
      sum += g;
      count++;
    }
  }
  if (count == 0) return null;
  return bandForAverage(sum / count);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.repo});

  final TeaRepository repo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final username = repo.account?.username.trim();
        final hello = (username == null || username.isEmpty)
            ? tr(context, (l) => l.welcomeBack, 'Welcome back')
            : tr(
                context,
                (l) => l.welcomeBackName(username),
                'Welcome back, $username',
              );
        final data = repo.profile;
        final phase = homePhase(
          loading: repo.loading,
          loadError: repo.loadError,
          hasProfile: data != null,
          hasDrinks: data != null && data.entries.isNotEmpty,
        );
        switch (phase) {
          case HomePhase.loading:
            return HomeLoadSkeleton(
              welcome: hello,
              loadingCopy: tr(context, (l) => l.loadingLog, kHomeLoadingCopy),
            );
          case HomePhase.error:
            return HomeLoadError(onRetry: repo.refresh);
          case HomePhase.empty:
            return _HomeEmpty(welcome: hello);
          case HomePhase.ready:
            return _HomeLoaded(welcome: hello, data: data!, repo: repo);
        }
      },
    );
  }
}

class _HomeEmpty extends StatelessWidget {
  const _HomeEmpty({required this.welcome});
  final String welcome;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(welcome, style: Theme.of(context).textTheme.titleLarge),
            const Spacer(),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: tokens.accentSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: BobaCupIcon(
                          color: tokens.ink,
                          pearlColor: tokens.accentSoft,
                          size: 32,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      tr(context, (l) => l.noDrinksYet, 'No drinks yet.'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/log'),
                      child: Text(
                        tr(
                          context,
                          (l) => l.logFirstDrink,
                          'Log your first drink',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class HomeLoadError extends StatelessWidget {
  const HomeLoadError({
    super.key,
    required this.onRetry,
    this.message,
  });
  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message ??
                        tr(
                          context,
                          (l) => l.loadLogError,
                          'Couldn’t load your log.',
                        ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(tr(context, (l) => l.retry, 'Retry')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeLoadSkeleton extends StatelessWidget {
  const HomeLoadSkeleton({
    super.key,
    this.welcome = 'Welcome back',
    this.loadingCopy,
  });
  final String welcome;
  final String? loadingCopy;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TeaSkeleton(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(welcome, style: Theme.of(context).textTheme.titleLarge),
            if (loadingCopy != null) ...[
              const SizedBox(height: 10),
              Text(
                loadingCopy!,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: TeaThemeTokens.of(context).muted,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: TeaBone(height: 62)),
                SizedBox(width: 10),
                Expanded(child: TeaBone(height: 62)),
                SizedBox(width: 10),
                Expanded(child: TeaBone(height: 62)),
              ],
            ),
            const SizedBox(height: 20),
            const TeaBone(height: 16, width: 80),
            const SizedBox(height: 12),
            const _ShopBone(),
            const SizedBox(height: 10),
            const _ShopBone(),
            const SizedBox(height: 10),
            const _ShopBone(),
          ],
        ),
      ),
    );
  }
}

class _ShopBone extends StatelessWidget {
  const _ShopBone();

  @override
  Widget build(BuildContext context) {
    return const GradeWashSurface(
      mark: null,
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Row(
          children: [
            TeaBone(height: 56, circle: true),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TeaBone(height: 16, width: 140),
                  SizedBox(height: 8),
                  TeaBone(height: 12, width: 72),
                ],
              ),
            ),
            TeaBone(height: 44, circle: true),
          ],
        ),
      ),
    );
  }
}

class _HomeLoaded extends StatefulWidget {
  const _HomeLoaded({
    required this.welcome,
    required this.data,
    required this.repo,
  });
  final String welcome;
  final TasteProfile data;
  final TeaRepository repo;

  @override
  State<_HomeLoaded> createState() => _HomeLoadedState();
}

class _HomeLoadedState extends State<_HomeLoaded> {
  HomeShopSort _sort = HomeShopSort.recent;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    _scrollOffset.value = _scrollController.offset;
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffset.dispose();
    super.dispose();
  }

  String? _latestDrinkForShop(String shopId) {
    for (final e in widget.data.entries) {
      if (e.shopId == shopId) return e.teaName;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final layout = widget.repo.account?.homeFeedLayout ?? HomeFeedLayout.list;
    final avgBand = overallAverageBand(widget.data.entries);
    final sorted = sortHomeShopFeed(widget.data.shopFeed, _sort);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: widget.repo.refresh,
        color: tokens.accent,
        backgroundColor: tokens.surface,
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: [
            // Welcome header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                widget.welcome,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 14),

            // Compact Diary Summary Strip
            Row(
              children: [
                Expanded(
                  child: _SummaryStatCard(
                    value: '${widget.data.entries.length}',
                    label: tr(context, (l) => l.homeCupsLabel, 'Cups'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryStatCard(
                    value: '${widget.data.shopFeed.length}',
                    label: tr(context, (l) => l.homeShopsLabel, 'Shops'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryStatCard(
                    value: avgBand?.label ?? '—',
                    label: tr(context, (l) => l.homeAvgGradeLabel, 'Avg grade'),
                    valueColor: avgBand == null
                        ? null
                        : colorsForMark(avgBand.label).$1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Shops eyebrow + segmented view toggle
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      tr(context, (l) => l.shopsHeading, 'Shops').toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: tokens.muted,
                      ),
                    ),
                  ),
                ),
                HomeFeedLayoutToggle(
                  layout: layout,
                  onChanged: widget.repo.updateHomeFeedLayout,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Sort pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SortPill(
                    key: const ValueKey('home-sort-recent'),
                    label: tr(context, (l) => l.sortRecent, 'Recent'),
                    selected: _sort == HomeShopSort.recent,
                    onTap: () => setState(() => _sort = HomeShopSort.recent),
                  ),
                  const SizedBox(width: 8),
                  _SortPill(
                    key: const ValueKey('home-sort-top'),
                    label: tr(context, (l) => l.sortTopRated, 'Top rated'),
                    selected: _sort == HomeShopSort.topRated,
                    onTap: () => setState(() => _sort = HomeShopSort.topRated),
                  ),
                  const SizedBox(width: 8),
                  _SortPill(
                    key: const ValueKey('home-sort-visits'),
                    label: tr(context, (l) => l.sortMostVisited, 'Most visited'),
                    selected: _sort == HomeShopSort.mostVisited,
                    onTap: () =>
                        setState(() => _sort = HomeShopSort.mostVisited),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (layout == HomeFeedLayout.grid)
              _HomeShopGrid(
                items: sorted,
                repo: widget.repo,
                scrollOffset: _scrollOffset,
              )
            else
              for (final item in sorted) ...[
                _ShopCard(
                  item: item,
                  repo: widget.repo,
                  latestDrink: _latestDrinkForShop(item.shop.id),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.value,
    required this.label,
    this.valueColor,
  });

  final String value;
  final String label;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: valueColor ?? tokens.ink,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: tokens.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortPill extends StatelessWidget {
  const _SortPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Material(
      color: selected ? tokens.accent : tokens.surfaceAlt,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? tokens.accent : tokens.borderColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? tokens.onAccent : tokens.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeShopGrid extends StatefulWidget {
  const _HomeShopGrid({
    required this.items,
    required this.repo,
    required this.scrollOffset,
  });

  final List<ShopFeedItem> items;
  final TeaRepository repo;
  final ValueNotifier<double> scrollOffset;

  @override
  State<_HomeShopGrid> createState() => _HomeShopGridState();
}

class _HomeShopGridState extends State<_HomeShopGrid> {
  static const _columns = 3;
  static const _rowGap = 14.0;
  static const _colGap = 8.0;

  int? _hoveredRow;
  int? _scrollFocusedRow;
  final List<GlobalKey> _rowKeys = [];

  int get _rowCount => (widget.items.length / _columns).ceil();

  @override
  void initState() {
    super.initState();
    _syncRowKeys();
    widget.scrollOffset.addListener(_updateScrollFocus);
  }

  @override
  void didUpdateWidget(covariant _HomeShopGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRowKeys();
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset.removeListener(_updateScrollFocus);
      widget.scrollOffset.addListener(_updateScrollFocus);
    }
  }

  @override
  void dispose() {
    widget.scrollOffset.removeListener(_updateScrollFocus);
    super.dispose();
  }

  void _syncRowKeys() {
    final needed = _rowCount;
    while (_rowKeys.length < needed) {
      _rowKeys.add(GlobalKey());
    }
    if (_rowKeys.length > needed) {
      _rowKeys.removeRange(needed, _rowKeys.length);
    }
  }

  void _updateScrollFocus() {
    if (!mounted) return;
    final offset = widget.scrollOffset.value;
    if (offset <= 16) {
      if (_scrollFocusedRow != null) {
        setState(() => _scrollFocusedRow = null);
      }
      return;
    }
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final focalY = viewportHeight * 0.42;
    int? bestRow;
    var bestDistance = double.infinity;
    for (var i = 0; i < _rowKeys.length; i++) {
      final box = _rowKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final centerY = box.localToGlobal(Offset(0, box.size.height / 2)).dy;
      final dist = (centerY - focalY).abs();
      if (dist < bestDistance) {
        bestDistance = dist;
        bestRow = i;
      }
    }
    if (bestRow != _scrollFocusedRow) {
      setState(() => _scrollFocusedRow = bestRow);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            (constraints.maxWidth - _colGap * (_columns - 1)) / _columns;
        final logoSize = (tileWidth - 20).clamp(68.0, kHomeGridLogoSize);
        final activeRow = _hoveredRow ?? _scrollFocusedRow;

        return Column(
          children: [
            for (var r = 0; r < _rowCount; r++) ...[
              if (r > 0) const SizedBox(height: _rowGap),
              MouseRegion(
                onEnter: (_) => setState(() => _hoveredRow = r),
                onExit: (_) {
                  if (_hoveredRow == r) setState(() => _hoveredRow = null);
                },
                child: AnimatedScale(
                  key: _rowKeys[r],
                  scale: activeRow == r ? 1.07 : 1.0,
                  duration: const Duration(milliseconds: 190),
                  curve: Curves.easeOutCubic,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var c = 0; c < _columns; c++) ...[
                        if (c > 0) const SizedBox(width: _colGap),
                        Expanded(
                          child: _cellAt(
                            context,
                            r * _columns + c,
                            logoSize,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _cellAt(BuildContext context, int index, double logoSize) {
    if (index >= widget.items.length) return const SizedBox.shrink();
    final item = widget.items[index];
    final brand = widget.repo.brandFor(item.shop);
    return HomeShopGridTile(
      item: item,
      brand: brand,
      logoUrl: widget.repo.publicLogoUrl(brand),
      logoSize: logoSize,
      onTap: () => context.push('/shops/${item.shop.id}'),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.item,
    required this.repo,
    this.latestDrink,
  });
  final ShopFeedItem item;
  final TeaRepository repo;
  final String? latestDrink;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final brand = repo.brandFor(item.shop);
    final rawWash = homeRowWash(brand: brand, gradeMark: item.band?.label);
    final subtitle = latestDrink == null || latestDrink!.trim().isEmpty
        ? visitCountCopy(context, item.visitCount)
        : '${visitCountCopy(context, item.visitCount)} · ${latestDrink!.trim()}';

    return GradeWashSurface(
      mark: item.band?.label,
      wash: rawWash,
      onTap: () => context.push('/shops/${item.shop.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 11, 14, 11),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.surface.withValues(alpha: 0.88),
                boxShadow: [
                  BoxShadow(
                    color: tokens.shadowColor,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ShopLogoCircle(
                size: 56,
                band: item.band,
                brand: brand,
                logoUrl: repo.publicLogoUrl(brand),
                showBobaIcon: true,
                fill: homeLogoCircleFill(item.band?.label),
                iconColor: rawWash,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShopNameText(
                    shop: item.shop,
                    nameStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tokens.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GradeOrDash(
              band: item.band,
              size: 44,
            ),
          ],
        ),
      ),
    );
  }
}

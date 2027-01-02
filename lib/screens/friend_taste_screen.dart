import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/models.dart';
import '../data/social.dart';
import '../data/tea_repository.dart';
import '../l10n/chrome.dart';
import '../theme/friend_wash.dart';
import '../theme/tokens.dart';
import '../widgets/drink_visit_facts.dart';
import '../widgets/grade_circle.dart';
import '../widgets/grade_wash_surface.dart';
import '../widgets/shop_name_text.dart';
import '../widgets/taste_stats_card.dart';
import '../widgets/tea_skeleton.dart';
import '../widgets/tea_type_chip.dart';
import '../widgets/topping_chip.dart';
import '../widgets/with_companions_line.dart';
import 'home_screen.dart';

class FriendTasteScreen extends StatefulWidget {
  const FriendTasteScreen({
    super.key,
    required this.repo,
    required this.userId,
  });

  final TeaRepository repo;
  final String userId;

  @override
  State<FriendTasteScreen> createState() => _FriendTasteScreenState();
}

class _FriendTasteScreenState extends State<FriendTasteScreen> {
  bool _loading = true;
  Object? _error;
  TasteProfile? _data;
  String _username = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final directory = await widget.repo.loadDirectory();
      DirectoryProfile? person;
      for (final p in directory) {
        if (p.id == widget.userId) person = p;
      }
      final data = await widget.repo.fetchFriendTaste(widget.userId);
      if (!mounted) return;
      setState(() {
        _username = person?.username.trim() ?? '';
        _data = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return HomeLoadError(
        onRetry: _load,
        message: tr(context, (l) => l.loadFriendError, kFriendErrorCopy),
      );
    }
    if (_loading || _data == null) {
      return _FriendSkeleton(
        username: _username.isEmpty
            ? tr(context, (l) => l.friendFallback, kFriendFallback)
            : _username,
      );
    }
    final tokens = TeaThemeTokens.of(context);
    final data = _data!;
    final recent = lastDrinks(data.entries);
    final displayName = _username.isEmpty
        ? tr(context, (l) => l.friendFallback, kFriendFallback)
        : _username;
    final hue = friendHueFor(widget.userId, displayName);
    final avatarFill = tokens.adaptAvatarWash(
      friendAvatarWash(widget.userId, displayName),
      sourceHue: hue,
    );
    final initials = usernameInitials(displayName);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Row(
            children: [
              Material(
                color: tokens.surfaceAlt,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: tr(context, (l) => l.back, kBackTooltip),
                  onPressed: () => context.go('/social'),
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: tokens.ink,
                    size: 20,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 20,
                backgroundColor: avatarFill,
                child: Text(
                  initials,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: initials.length > 1 ? 14 : 16,
                    color: friendInitialsColor(avatarFill),
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      drinksLoggedChrome(context, data.entries.length),
                      style: TextStyle(
                        color: tokens.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              tr(context, (l) => l.tasteProfile, kFriendTasteTitle)
                  .toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: tokens.muted,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TasteStatsCard(
            data: data,
            shopLogoUrl: (shop) =>
                widget.repo.publicLogoUrl(widget.repo.brandFor(shop)),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(
              tr(context, (l) => l.lastDrinks, kFriendLastDrinksTitle)
                  .toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: tokens.muted,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 22,
                ),
                child: Text(
                  tr(context, (l) => l.noDrinksYetShort, kFriendNoDrinksCopy),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tokens.muted),
                ),
              ),
            )
          else
            for (final drink in recent) ...[
              FriendDrinkCard(drink: drink),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class FriendDrinkCard extends StatelessWidget {
  const FriendDrinkCard({super.key, required this.drink});

  final DrinkEntryRow drink;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final letter = drink.letter?.letter ?? '—';
    final hasRightColumn =
        drink.companions.isNotEmpty || drink.toppings.isNotEmpty;
    return GradeWashSurface(
      mark: drink.letter?.letter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (drink.letter != null)
              GradeCircle(mark: letter, size: 38)
            else
              const GradeOrDash(band: null, size: 38),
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
                      fontSize: 14.5,
                      color: tokens.ink,
                      height: 1.2,
                    ),
                  ),
                  if (drink.shop != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.storefront_outlined,
                          size: 12,
                          color: tokens.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: ShopNameText(
                            shop: drink.shop!,
                            nameStyle: TextStyle(
                              color: tokens.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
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
    );
  }
}

class _FriendSkeleton extends StatelessWidget {
  const _FriendSkeleton({required this.username});
  final String username;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TeaSkeleton(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(username, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(
              tr(context, (l) => l.loadingTheirLog, kFriendLoadingCopy),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: TeaThemeTokens.of(context).muted,
              ),
            ),
            const SizedBox(height: 20),
            const TeaBone(height: 120),
            const SizedBox(height: 16),
            const TeaBone(height: 88),
            const SizedBox(height: 12),
            const TeaBone(height: 88),
          ],
        ),
      ),
    );
  }
}

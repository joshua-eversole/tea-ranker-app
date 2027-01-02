import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/hangouts.dart';
import '../data/models.dart';
import '../data/social.dart';
import '../data/tea_repository.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import '../widgets/tea_skeleton.dart';
import 'friend_taste_screen.dart';
import 'home_screen.dart';

class FriendHangoutDrinkScreen extends StatefulWidget {
  const FriendHangoutDrinkScreen({
    super.key,
    required this.repo,
    required this.userId,
    required this.drinkId,
  });

  final TeaRepository repo;
  final String userId;
  final String drinkId;

  @override
  State<FriendHangoutDrinkScreen> createState() =>
      _FriendHangoutDrinkScreenState();
}

class _FriendHangoutDrinkScreenState extends State<FriendHangoutDrinkScreen> {
  bool _loading = true;
  Object? _error;
  DrinkEntryRow? _drink;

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
      final drink = await widget.repo.fetchFriendDrink(
        friendId: widget.userId,
        drinkId: widget.drinkId,
      );
      if (!mounted) return;
      setState(() {
        _drink = drink;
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
    final tokens = TeaThemeTokens.of(context);
    if (_error != null) {
      return HomeLoadError(
        onRetry: _load,
        message: tr(
          context,
          (l) => l.loadHangoutDrinkError,
          kHangoutDrinkErrorCopy,
        ),
      );
    }
    if (_loading || _drink == null) {
      return SafeArea(
        child: TeaSkeleton(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                tr(
                  context,
                  (l) => l.loadingTheirDrink,
                  kHangoutDrinkLoadingCopy,
                ),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 20),
              const TeaBone(height: 120),
            ],
          ),
        ),
      );
    }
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
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/social/friends/${widget.userId}');
                    }
                  },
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
              Expanded(
                child: Text(
                  _drink!.shop == null
                      ? _drink!.teaName
                      : shopLineName(_drink!.shop!, appLanguageOf(context)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FriendDrinkCard(drink: _drink!),
        ],
      ),
    );
  }
}

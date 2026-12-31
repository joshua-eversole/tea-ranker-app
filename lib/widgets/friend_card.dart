import 'package:flutter/material.dart';

import '../data/social.dart';
import '../l10n/chrome.dart';
import '../theme/friend_wash.dart';
import '../theme/tokens.dart';

class FriendCard extends StatelessWidget {
  const FriendCard({
    super.key,
    required this.friend,
    required this.drinkCount,
    this.onTap,
  });

  final DirectoryProfile friend;
  final int drinkCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final hue = friendHueFor(friend.id, friend.username);
    final wash = tokens.adaptWash(
      friendCardWash(friend.id, friend.username),
      sourceHue: hue,
    );
    final avatarFill = tokens.adaptAvatarWash(
      friendAvatarWash(friend.id, friend.username),
      sourceHue: hue,
    );
    final initials = usernameInitials(friend.username);
    final favorite = trimFavoriteDrink(friend.favoriteDrink);
    final displayName = friend.username.trim().isEmpty
        ? tr(context, (l) => l.friendFallback, kFriendFallback)
        : friend.username.trim();
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.cardRadius),
      side: BorderSide(color: tokens.borderColor, width: tokens.borderWidth),
    );

    return Material(
      color: wash,
      elevation: tokens.cardElevation,
      shadowColor: tokens.shadowColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: avatarFill,
                child: Text(
                  initials,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: initials.length > 1 ? 16 : 18,
                    color: friendInitialsColor(avatarFill),
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      drinksLoggedChrome(context, drinkCount),
                      style: TextStyle(
                        color: tokens.muted,
                        fontSize: 14,
                      ),
                    ),
                    if (favorite != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        favoriteDrinkLineChrome(context, favorite),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.muted,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: tokens.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

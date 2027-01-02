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
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.surface.withValues(alpha: 0.85),
                ),
                child: CircleAvatar(
                  radius: 23,
                  backgroundColor: avatarFill,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: initials.length > 1 ? 15 : 17,
                      color: friendInitialsColor(avatarFill),
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface.withValues(
                          alpha: tokens.isDark ? 0.65 : 0.78,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                        border: Border.all(color: tokens.borderColor),
                      ),
                      child: Text(
                        drinksLoggedChrome(context, drinkCount),
                        style: TextStyle(
                          color: tokens.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (favorite != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.local_cafe_rounded,
                            size: 13,
                            color: tokens.muted,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              favoriteDrinkLineChrome(context, favorite),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: tokens.muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.surface.withValues(
                    alpha: tokens.isDark ? 0.45 : 0.65,
                  ),
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: tokens.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

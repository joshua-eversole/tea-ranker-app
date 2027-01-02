import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/hangouts.dart';
import '../data/social.dart';
import '../data/tea_repository.dart';
import '../grading/grade.dart';
import '../l10n/chrome.dart';
import '../theme/friend_wash.dart';
import '../theme/tokens.dart';
import '../widgets/friend_card.dart';
import '../widgets/tea_skeleton.dart';
import 'home_screen.dart';

enum SocialPhase { loading, error, ready }

SocialPhase socialPhase({required bool loading, required Object? error}) {
  if (error != null) return SocialPhase.error;
  if (loading) return SocialPhase.loading;
  return SocialPhase.ready;
}

class SocialScreen extends StatefulWidget {
  const SocialScreen({super.key, required this.repo});

  final TeaRepository repo;

  @override
  State<SocialScreen> createState() => _SocialScreenState();
}

class _SocialScreenState extends State<SocialScreen> {
  final _search = TextEditingController();
  bool _loading = true;
  Object? _error;
  List<DirectoryProfile> _directory = const [];
  List<FriendshipRow> _friendships = const [];
  List<HangoutInvite> _hangouts = const [];
  Map<String, int> _drinkCounts = const {};
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await _loadSocial();
      if (!mounted) return;
      setState(() {
        _directory = snapshot.directory;
        _friendships = snapshot.friendships;
        _hangouts = snapshot.hangouts;
        _drinkCounts = snapshot.drinkCounts;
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

  Map<String, DirectoryProfile> get _byId => {
    for (final p in _directory) p.id: p,
  };

  Future<void> _send(String friendId) async {
    setState(() => _busyId = friendId);
    try {
      await widget.repo.sendFriendRequest(friendId);
      await _reloadQuiet();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, (l) => l.sendRequestFailed, kSendRequestFailedCopy),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _respond(String requesterId, FriendshipStatus status) async {
    setState(() => _busyId = requesterId);
    try {
      await widget.repo.respondToInvite(
        requesterId: requesterId,
        status: status,
      );
      await _reloadQuiet();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == FriendshipStatus.accepted
                ? tr(
                    context,
                    (l) => l.acceptInviteFailed,
                    kAcceptInviteFailedCopy,
                  )
                : tr(
                    context,
                    (l) => l.declineInviteFailed,
                    kDeclineInviteFailedCopy,
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<
    ({
      List<DirectoryProfile> directory,
      List<FriendshipRow> friendships,
      List<HangoutInvite> hangouts,
      Map<String, int> drinkCounts,
    })
  >
  _loadSocial() async {
    final directory = await widget.repo.loadDirectory();
    final friendships = await widget.repo.loadFriendships();
    final hangouts = await widget.repo.loadHangoutInvites();
    final me = widget.repo.userId ?? '';
    final friends = acceptedFriends(
      me: me,
      rows: friendships,
      directory: {for (final p in directory) p.id: p},
    );
    final drinkCounts = await widget.repo.loadFriendDrinkCounts([
      for (final f in friends) f.id,
    ]);
    return (
      directory: directory,
      friendships: friendships,
      hangouts: hangouts,
      drinkCounts: drinkCounts,
    );
  }

  Future<void> _reloadQuiet() async {
    final snapshot = await _loadSocial();
    if (!mounted) return;
    setState(() {
      _directory = snapshot.directory;
      _friendships = snapshot.friendships;
      _hangouts = snapshot.hangouts;
      _drinkCounts = snapshot.drinkCounts;
      _loading = false;
      _error = null;
    });
  }

  Future<void> _respondHangout(HangoutInvite invite, bool accept) async {
    setState(() => _busyId = 'h-${invite.companion.drinkEntryId}');
    try {
      if (accept) {
        if (!mounted) return;
        context.push(invite.prefill.toLocation());
      } else {
        await widget.repo.declineHangoutInvite(invite.companion.drinkEntryId);
        await _reloadQuiet();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept
                ? tr(
                    context,
                    (l) => l.openHangoutFailed,
                    kOpenHangoutFailedCopy,
                  )
                : tr(
                    context,
                    (l) => l.declineInviteFailed,
                    kDeclineInviteFailedCopy,
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final phase = socialPhase(loading: _loading, error: _error);
    switch (phase) {
      case SocialPhase.loading:
        return const _SocialSkeleton();
      case SocialPhase.error:
        return HomeLoadError(
          onRetry: _reload,
          message: tr(context, (l) => l.loadSocialError, kSocialErrorCopy),
        );
      case SocialPhase.ready:
        break;
    }

    final tokens = TeaThemeTokens.of(context);
    final me = widget.repo.userId ?? '';
    final needle = _search.text.trim();
    final matches = searchDirectory(
      me: me,
      needle: _search.text,
      directory: _directory,
    );
    final invites = incomingInvitations(me: me, rows: _friendships);
    final friends = acceptedFriends(
      me: me,
      rows: _friendships,
      directory: _byId,
    );
    final hasAnyInvites = invites.isNotEmpty || _hangouts.isNotEmpty;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _reloadQuiet,
        color: tokens.accent,
        backgroundColor: tokens.surface,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    tr(context, (l) => l.socialTitle, kSocialTitle),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (friends.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadii.chip),
                      border: Border.all(color: tokens.borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          size: 15,
                          color: tokens.ink,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${friends.length}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: tokens.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Pill Search Bar
            TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              decoration: InputDecoration(
                hintText: tr(
                  context,
                  (l) => l.searchUsernames,
                  kSocialSearchHint,
                ),
                filled: true,
                fillColor: tokens.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: tokens.muted,
                ),
                suffixIcon: needle.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: tokens.muted,
                        ),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  borderSide: BorderSide(color: tokens.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  borderSide: BorderSide(color: tokens.accent, width: 1.5),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),

            if (needle.isNotEmpty) ...[
              const SizedBox(height: 10),
              _SearchResults(
                needle: _search.text,
                matches: matches,
                me: me,
                friendships: _friendships,
                busyId: _busyId,
                onSend: _send,
              ),
            ],

            if (hasAnyInvites) ...[
              const SizedBox(height: 22),
              if (invites.isNotEmpty) ...[
                _SectionEyebrow(
                  title: tr(context, (l) => l.invitations, kInvitationsTitle),
                  count: invites.length,
                ),
                const SizedBox(height: 10),
                for (final invite in invites) ...[
                  _InviteTile(
                    requesterId: invite.userId,
                    username:
                        _byId[invite.userId]?.username ??
                        tr(context, (l) => l.someone, kSomeoneLabel),
                    busy: _busyId == invite.userId,
                    onAccept: () =>
                        _respond(invite.userId, FriendshipStatus.accepted),
                    onDecline: () =>
                        _respond(invite.userId, FriendshipStatus.declined),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              if (_hangouts.isNotEmpty) ...[
                if (invites.isNotEmpty) const SizedBox(height: 10),
                _SectionEyebrow(
                  title: tr(
                    context,
                    (l) => l.hangoutInvitations,
                    kHangoutInvitationsTitle,
                  ),
                  count: _hangouts.length,
                ),
                const SizedBox(height: 10),
                for (final hangout in _hangouts) ...[
                  HangoutInviteTile(
                    invite: hangout,
                    busy: _busyId == 'h-${hangout.companion.drinkEntryId}',
                    onAccept: () => _respondHangout(hangout, true),
                    onDecline: () => _respondHangout(hangout, false),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ],

            const SizedBox(height: 22),
            _SectionEyebrow(
              title: tr(context, (l) => l.friendsTitle, kFriendsTitle),
              count: friends.isEmpty ? null : friends.length,
            ),
            const SizedBox(height: 10),
            if (friends.isEmpty)
              _EmptySocialCard(
                icon: Icons.groups_rounded,
                message: tr(context, (l) => l.noFriends, kNoFriendsCopy),
              )
            else
              for (final friend in friends) ...[
                FriendCard(
                  friend: friend,
                  drinkCount: _drinkCounts[friend.id] ?? 0,
                  onTap: () => context.push('/social/friends/${friend.id}'),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _SectionEyebrow extends StatelessWidget {
  const _SectionEyebrow({required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: tokens.muted,
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                borderRadius: BorderRadius.circular(AppRadii.chip),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: tokens.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptySocialCard extends StatelessWidget {
  const _EmptySocialCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: tokens.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: tokens.ink),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: tokens.muted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.needle,
    required this.matches,
    required this.me,
    required this.friendships,
    required this.busyId,
    required this.onSend,
  });

  final String needle;
  final List<DirectoryProfile> matches;
  final String me;
  final List<FriendshipRow> friendships;
  final String? busyId;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    if (needle.trim().isEmpty) return const SizedBox.shrink();
    if (matches.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.person_search_rounded, size: 20, color: tokens.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr(context, (l) => l.searchEmpty, kSocialSearchEmpty),
                  style: TextStyle(color: tokens.muted),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < matches.length; i++) ...[
            if (i > 0) Divider(height: 1, color: tokens.borderColor),
            _SearchTile(
              person: matches[i],
              relation: friendRelation(
                me: me,
                other: matches[i].id,
                rows: friendships,
              ),
              busy: busyId == matches[i].id,
              onSend: () => onSend(matches[i].id),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchTile extends StatelessWidget {
  const _SearchTile({
    required this.person,
    required this.relation,
    required this.busy,
    required this.onSend,
  });

  final DirectoryProfile person;
  final FriendRelation relation;
  final bool busy;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final hue = friendHueFor(person.id, person.username);
    final avatarFill = tokens.adaptAvatarWash(
      friendAvatarWash(person.id, person.username),
      sourceHue: hue,
    );
    final initials = usernameInitials(person.username);
    final canSend = canSendFriendRequest(relation) && !busy;

    Widget statusPill(String label) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: tokens.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadii.chip),
          border: Border.all(color: tokens.borderColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: tokens.muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: avatarFill,
            child: Text(
              initials,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: initials.length > 1 ? 12 : 14,
                color: friendInitialsColor(avatarFill),
                height: 1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              person.username,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: tokens.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          switch (relation) {
            FriendRelation.accepted => statusPill(
              tr(context, (l) => l.alreadyFriends, kAlreadyFriendsLabel),
            ),
            FriendRelation.outgoingPending => statusPill(
              tr(context, (l) => l.requestSent, kFriendRequestSentLabel),
            ),
            FriendRelation.incomingPending => statusPill(
              tr(context, (l) => l.invitedYou, kInvitedYouLabel),
            ),
            _ => FilledButton(
              onPressed: canSend ? onSend : null,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 36),
              ),
              child: Text(
                busy
                    ? tr(context, (l) => l.sendingRequest, kSendingRequestLabel)
                    : tr(
                        context,
                        (l) => l.sendFriendRequest,
                        kSendFriendRequestLabel,
                      ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
          },
        ],
      ),
    );
  }
}

class HangoutInviteTile extends StatelessWidget {
  const HangoutInviteTile({
    super.key,
    required this.invite,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final HangoutInvite invite;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(invite.localDay);
    final shopLabel = invite.shopLine(appLanguageOf(context));
    final senderName = invite.senderUsername.isEmpty
        ? tr(context, (l) => l.someone, kSomeoneLabel)
        : invite.senderUsername;
    final hue = friendHueFor(invite.senderId, senderName);
    final avatarFill = tokens.adaptAvatarWash(
      friendAvatarWash(invite.senderId, senderName),
      sourceHue: hue,
    );
    final initials = usernameInitials(senderName);
    final ticketFill = tokens.adaptWash(
      gradeWash('S'),
      sourceHue: AppColors.gradeS,
    );

    return Card(
      color: ticketFill,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: avatarFill,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: initials.length > 1 ? 13 : 15,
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
                        senderName,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: tokens.ink,
                        ),
                      ),
                      if (shopLabel.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.storefront_outlined,
                              size: 14,
                              color: tokens.muted,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                shopLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: tokens.ink,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surface.withValues(
                      alpha: tokens.isDark ? 0.65 : 0.85,
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.chip),
                    border: Border.all(color: tokens.borderColor),
                  ),
                  child: Text(
                    date,
                    style: TextStyle(
                      color: tokens.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: busy ? null : onDecline,
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.muted,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  child: Text(
                    tr(context, (l) => l.decline, kDeclineInviteLabel),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: busy ? null : onAccept,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                  ),
                  child: Text(tr(context, (l) => l.accept, kAcceptInviteLabel)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InviteTile extends StatelessWidget {
  const _InviteTile({
    required this.requesterId,
    required this.username,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final String requesterId;
  final String username;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final hue = friendHueFor(requesterId, username);
    final avatarFill = tokens.adaptAvatarWash(
      friendAvatarWash(requesterId, username),
      sourceHue: hue,
    );
    final initials = usernameInitials(username);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: avatarFill,
              child: Text(
                initials,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: initials.length > 1 ? 13 : 15,
                  color: friendInitialsColor(avatarFill),
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                username,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: tokens.ink,
                ),
              ),
            ),
            TextButton(
              onPressed: busy ? null : onDecline,
              style: TextButton.styleFrom(
                foregroundColor: tokens.muted,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(tr(context, (l) => l.decline, kDeclineInviteLabel)),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: busy ? null : onAccept,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(tr(context, (l) => l.accept, kAcceptInviteLabel)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialSkeleton extends StatelessWidget {
  const _SocialSkeleton();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: TeaSkeleton(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr(context, (l) => l.socialTitle, kSocialTitle),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              tr(context, (l) => l.loadingFriends, kSocialLoadingCopy),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: TeaThemeTokens.of(context).muted,
              ),
            ),
            const SizedBox(height: 18),
            const TeaBone(height: 46),
            const SizedBox(height: 22),
            const TeaBone(height: 16, width: 96),
            const SizedBox(height: 12),
            const TeaBone(height: 78),
            const SizedBox(height: 12),
            const TeaBone(height: 78),
          ],
        ),
      ),
    );
  }
}

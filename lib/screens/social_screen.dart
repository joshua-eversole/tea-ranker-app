import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/hangouts.dart';
import '../data/social.dart';
import '../data/tea_repository.dart';
import '../l10n/chrome.dart';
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

    final me = widget.repo.userId ?? '';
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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          Text(
            tr(context, (l) => l.socialTitle, kSocialTitle),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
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
              prefixIcon: const Icon(Icons.search_rounded),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _SearchResults(
            needle: _search.text,
            matches: matches,
            me: me,
            friendships: _friendships,
            busyId: _busyId,
            onSend: _send,
          ),
          const SizedBox(height: 28),
          Text(
            tr(context, (l) => l.invitations, kInvitationsTitle),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (invites.isEmpty && _hangouts.isEmpty)
            Text(
              tr(context, (l) => l.noInvitations, kNoInvitationsCopy),
              style: TextStyle(color: TeaThemeTokens.of(context).muted),
            )
          else ...[
            for (final invite in invites)
              _InviteTile(
                username:
                    _byId[invite.userId]?.username ??
                    tr(context, (l) => l.someone, kSomeoneLabel),
                busy: _busyId == invite.userId,
                onAccept: () =>
                    _respond(invite.userId, FriendshipStatus.accepted),
                onDecline: () =>
                    _respond(invite.userId, FriendshipStatus.declined),
              ),
            if (_hangouts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                tr(
                  context,
                  (l) => l.hangoutInvitations,
                  kHangoutInvitationsTitle,
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final hangout in _hangouts)
                HangoutInviteTile(
                  invite: hangout,
                  busy: _busyId == 'h-${hangout.companion.drinkEntryId}',
                  onAccept: () => _respondHangout(hangout, true),
                  onDecline: () => _respondHangout(hangout, false),
                ),
            ],
          ],
          const SizedBox(height: 28),
          Text(
            tr(context, (l) => l.friendsTitle, kFriendsTitle),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (friends.isEmpty)
            Text(
              tr(context, (l) => l.noFriends, kNoFriendsCopy),
              style: TextStyle(color: TeaThemeTokens.of(context).muted),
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
    final muted = TeaThemeTokens.of(context).muted;
    if (needle.trim().isEmpty) {
      return Text(
        tr(context, (l) => l.searchIdle, kSocialSearchIdle),
        style: TextStyle(color: muted),
      );
    }
    if (matches.isEmpty) {
      return Text(
        tr(context, (l) => l.searchEmpty, kSocialSearchEmpty),
        style: TextStyle(color: muted),
      );
    }
    return Column(
      children: [
        for (final person in matches)
          _SearchTile(
            person: person,
            relation: friendRelation(
              me: me,
              other: person.id,
              rows: friendships,
            ),
            busy: busyId == person.id,
            onSend: () => onSend(person.id),
          ),
      ],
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
    final muted = TeaThemeTokens.of(context).muted;
    final canSend = canSendFriendRequest(relation) && !busy;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: 8,
      title: Text(
        person.username,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      trailing: switch (relation) {
        FriendRelation.accepted => Text(
          tr(context, (l) => l.alreadyFriends, kAlreadyFriendsLabel),
          style: TextStyle(color: muted),
        ),
        FriendRelation.outgoingPending => Text(
          tr(context, (l) => l.requestSent, kFriendRequestSentLabel),
          style: TextStyle(color: muted),
        ),
        FriendRelation.incomingPending => Text(
          tr(context, (l) => l.invitedYou, kInvitedYouLabel),
          style: TextStyle(color: muted),
        ),
        _ => TextButton(
          onPressed: canSend ? onSend : null,
          child: Text(
            busy
                ? tr(context, (l) => l.sendingRequest, kSendingRequestLabel)
                : tr(
                    context,
                    (l) => l.sendFriendRequest,
                    kSendFriendRequestLabel,
                  ),
          ),
        ),
      },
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
    final date = MaterialLocalizations.of(
      context,
    ).formatMediumDate(invite.localDay);
    final shopLabel = invite.shopLine(appLanguageOf(context));
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              invite.senderUsername.isEmpty
                  ? tr(context, (l) => l.someone, kSomeoneLabel)
                  : invite.senderUsername,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (shopLabel.isNotEmpty)
              Text(
                shopLabel,
                style: TextStyle(color: TeaThemeTokens.of(context).muted),
              ),
            Text(
              date,
              style: TextStyle(color: TeaThemeTokens.of(context).muted),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: busy ? null : onDecline,
                  child: Text(
                    tr(context, (l) => l.decline, kDeclineInviteLabel),
                  ),
                ),
                FilledButton(
                  onPressed: busy ? null : onAccept,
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
    required this.username,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final String username;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                username,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: busy ? null : onDecline,
              child: Text(tr(context, (l) => l.decline, kDeclineInviteLabel)),
            ),
            FilledButton(
              onPressed: busy ? null : onAccept,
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
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              tr(context, (l) => l.socialTitle, kSocialTitle),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              tr(context, (l) => l.loadingFriends, kSocialLoadingCopy),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: TeaThemeTokens.of(context).muted,
              ),
            ),
            const SizedBox(height: 20),
            const TeaBone(height: 48),
            const SizedBox(height: 16),
            const TeaBone(height: 20, width: 120),
            const SizedBox(height: 12),
            const TeaBone(height: 64),
            const SizedBox(height: 12),
            const TeaBone(height: 64),
          ],
        ),
      ),
    );
  }
}

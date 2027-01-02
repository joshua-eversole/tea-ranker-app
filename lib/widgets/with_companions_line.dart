import 'package:flutter/material.dart';

import '../data/hangouts.dart';
import '../data/models.dart';
import '../data/social.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';

class WithCompanionsLine extends StatelessWidget {
  const WithCompanionsLine({
    super.key,
    required this.companions,
    this.onTapLinked,
    this.compact = false,
    this.alignment = WrapAlignment.start,
  });

  final List<DrinkCompanionView> companions;
  final void Function(DrinkCompanionView companion)? onTapLinked;
  final bool compact;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final named = [
      for (final c in companions)
        if (c.username.trim().isNotEmpty) c,
    ];
    if (named.isEmpty) return const SizedBox.shrink();
    final fontSize = compact ? 12.0 : 13.0;
    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : 8),
      child: Wrap(
        alignment: alignment,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 0,
        runSpacing: compact ? 2 : 4,
        children: [
          Text(
            tr(context, (l) => l.withPrefix, 'With '),
            style: TextStyle(color: tokens.muted, fontSize: fontSize),
          ),
          for (var i = 0; i < named.length; i++) ...[
            _Name(
              companion: named[i],
              compact: compact,
              onTap: named[i].hasLinkedPeer
                  ? () => onTapLinked?.call(named[i])
                  : null,
            ),
            if (i != named.length - 1)
              Text(
                ', ',
                style: TextStyle(color: tokens.muted, fontSize: fontSize),
              ),
          ],
        ],
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.companion, this.onTap, this.compact = false});
  final DrinkCompanionView companion;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final style = TextStyle(
      color: onTap == null ? tokens.muted : tokens.ink,
      fontSize: compact ? 12 : 13,
      fontWeight: onTap == null ? FontWeight.w400 : FontWeight.w600,
      decoration: onTap == null ? null : TextDecoration.underline,
      decorationColor: tokens.ink,
    );
    if (onTap == null) {
      return Text(companion.username, style: style);
    }
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compact ? 24 : AppLayout.minTap),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(companion.username, style: style),
        ),
      ),
    );
  }
}

Future<Set<String>?> showCompanionsSheet({
  required BuildContext context,
  required List<DirectoryProfile> friends,
  required Set<String> selected,
}) {
  final tokens = TeaThemeTokens.of(context);
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.surface,
    barrierColor: tokens.ink.withValues(alpha: 0.35),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(tokens.cardRadius),
      ),
    ),
    builder: (context) => _CompanionsSheet(friends: friends, initial: selected),
  );
}

class _CompanionsSheet extends StatefulWidget {
  const _CompanionsSheet({required this.friends, required this.initial});
  final List<DirectoryProfile> friends;
  final Set<String> initial;

  @override
  State<_CompanionsSheet> createState() => _CompanionsSheetState();
}

class _CompanionsSheetState extends State<_CompanionsSheet> {
  late final Set<String> _selected = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tr(context, (l) => l.withAnyone, kWithAnyoneLabel),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (widget.friends.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  tr(context, (l) => l.noFriends, kNoFriendsCopy),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TeaThemeTokens.of(context).muted),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final friend in widget.friends)
                      CheckboxListTile(
                        value: _selected.contains(friend.id),
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selected.add(friend.id);
                            } else {
                              _selected.remove(friend.id);
                            }
                          });
                        },
                        title: Text(friend.username),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                  ],
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.pop(context, _selected),
              child: Text(
                tr(context, (l) => l.hangoutSheetDone, kHangoutSheetDoneLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

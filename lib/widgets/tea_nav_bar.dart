import 'package:flutter/material.dart';

import '../l10n/chrome.dart';
import '../theme/tokens.dart';

/// Evenly spaced Home / Map / Social / Profile pills.
///
/// Replaces `google_nav_bar`: expanding GButtons measured text on a later
/// frame, so first-load “Home” sat outside the black pill, leftover “om”
/// showed on the logger, and the selected tab shoved the other icons.
/// Each tab owns an equal [Expanded] slot. The Add slot stays a left
/// overhang and is not part of this row.
class TeaNavBar extends StatelessWidget {
  const TeaNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  /// `-1` when logger / shop details are open — icons only, no leftover label.
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const tabIcons = <IconData>[
    Icons.home_rounded,
    Icons.map_rounded,
    Icons.groups_rounded,
    Icons.person_rounded,
  ];

  List<String> _labels(BuildContext context) => [
    tr(context, (l) => l.navHome, 'Home'),
    tr(context, (l) => l.navMap, 'Map'),
    tr(context, (l) => l.navSocial, 'Social'),
    tr(context, (l) => l.navProfile, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    return Row(
      children: [
        for (var i = 0; i < tabIcons.length; i++)
          Expanded(
            child: _TeaNavTab(
              icon: tabIcons[i],
              label: labels[i],
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
            ),
          ),
      ],
    );
  }
}

class _TeaNavTab extends StatelessWidget {
  const _TeaNavTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final color = selected ? tokens.onAccent : tokens.muted;
    final pill = selected
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.accent,
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadii.chip),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: tokens.onAccent,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          )
        : Icon(icon, size: 20, color: color);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: AppLayout.barContentHeight,
          child: Center(child: pill),
        ),
      ),
    );
  }
}

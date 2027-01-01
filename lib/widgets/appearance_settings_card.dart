import 'package:flutter/material.dart';

import '../l10n/chrome.dart';
import '../theme/tokens.dart';

String teaMoodLabel(BuildContext context, TeaThemeMood mood) {
  switch (mood) {
    case TeaThemeMood.milkTea:
      return tr(context, (l) => l.themeMilkTea, 'Milk Tea');
    case TeaThemeMood.whiteTea:
      return tr(context, (l) => l.themeWhiteTea, 'White Tea');
    case TeaThemeMood.honeyOolong:
      return tr(context, (l) => l.themeHoneyOolong, 'Honey Oolong');
    case TeaThemeMood.matcha:
      return tr(context, (l) => l.themeMatcha, 'Matcha');
    case TeaThemeMood.roastedPuer:
      return tr(context, (l) => l.themeRoastedPuer, 'Roasted Pu’er');
  }
}

/// Profile card for switching between the 5 tea themes and toggling
/// custom tea-type / topping chip colors.
class AppearanceSettingsCard extends StatelessWidget {
  const AppearanceSettingsCard({
    super.key,
    required this.mood,
    required this.showChipColors,
    required this.onMoodChanged,
    required this.onShowChipColorsChanged,
  });

  final TeaThemeMood mood;
  final bool showChipColors;
  final ValueChanged<TeaThemeMood> onMoodChanged;
  final ValueChanged<bool> onShowChipColorsChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, (l) => l.teaThemeLabel, 'Tea theme'),
              style: TextStyle(
                color: tokens.muted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in TeaThemeMood.values)
                  _MoodPill(
                    key: ValueKey('theme-mood-${option.storageKey}'),
                    mood: option,
                    label: teaMoodLabel(context, option),
                    selected: option == mood,
                    onTap: () => onMoodChanged(option),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: tokens.borderColor),
            const SizedBox(height: 4),
            SwitchListTile(
              key: const ValueKey('show-chip-colors-switch'),
              contentPadding: EdgeInsets.zero,
              value: showChipColors,
              onChanged: onShowChipColorsChanged,
              title: Text(
                tr(
                  context,
                  (l) => l.showChipColorsTitle,
                  'Tea & topping colors',
                ),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: tokens.ink,
                ),
              ),
              subtitle: Text(
                tr(
                  context,
                  (l) => l.showChipColorsSubtitle,
                  'Show custom colors on tea types and toppings, or switch off for calm theme-matched chips.',
                ),
                style: TextStyle(color: tokens.muted, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodPill extends StatelessWidget {
  const _MoodPill({
    super.key,
    required this.mood,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final TeaThemeMood mood;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeTokens = TeaThemeTokens.of(context);
    final preview = TeaThemeTokens.forMood(mood);
    final bg = selected ? activeTokens.accent : activeTokens.surfaceAlt;
    final fg = selected ? activeTokens.onAccent : activeTokens.ink;
    final side = selected
        ? BorderSide(color: activeTokens.accent, width: 1.5)
        : BorderSide(color: activeTokens.borderColor);

    return Material(
      color: bg,
      shape: StadiumBorder(side: side),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTap),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: preview.canvas,
                    shape: BoxShape.circle,
                    border: Border.all(color: preview.accent, width: 3.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

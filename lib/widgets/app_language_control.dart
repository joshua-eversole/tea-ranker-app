import 'package:flutter/material.dart';

import '../data/models.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';

/// Profile language picker. Option labels stay English / 繁體中文 / Mix.
class AppLanguageControl extends StatelessWidget {
  const AppLanguageControl({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AppLanguage value;
  final ValueChanged<AppLanguage> onChanged;

  static const options = <(AppLanguage, String)>[
    (AppLanguage.en, 'English'),
    (AppLanguage.zh, '繁體中文'),
    (AppLanguage.mix, 'Mix'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, (l) => l.languageLabel, 'Language'),
          style: const TextStyle(color: AppColors.chocolate),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _LanguageChip(
                  key: ValueKey('app-language-${options[i].$1.name}'),
                  label: options[i].$2,
                  selected: value == options[i].$1,
                  onTap: () => onChanged(options[i].$1),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            context,
            (l) => l.languageHint,
            'English or 繁體中文 for the whole UI. Mix keeps English chrome and shows both shop names.',
          ),
          style: const TextStyle(color: AppColors.chocolate, fontSize: 12),
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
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
    return Material(
      color: selected ? AppColors.boba : AppColors.seed,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppLayout.minTap),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: selected ? Colors.white : AppColors.boba,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

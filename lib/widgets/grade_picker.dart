import 'package:flutter/material.dart';

import '../grading/grade.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';

const kSubratingSkipHint = 'Optional. Tap a letter, tap again to skip.';

enum SubratingKind {
  tea('Tea'),
  toppings('Toppings'),
  taste('Taste'),
  price('Price');

  const SubratingKind(this.label);
  final String label;
}

/// Overall logger control: six filled squares, required pick (no skip).
class GradeSegments extends StatelessWidget {
  const GradeSegments({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final LetterGrade? selected;
  final ValueChanged<LetterGrade> onPick;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Row(
      children: [
        for (final g in LetterGrade.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 140),
                  opacity: selected == null || selected == g ? 1.0 : 0.48,
                  child: Material(
                    color: colorsForMark(g.letter).$1,
                    elevation: selected == g ? 3 : 0,
                    shadowColor: tokens.shadowColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: selected == g ? tokens.ink : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onPick(g),
                      child: Center(
                        child: Text(
                          g.letter,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: colorsForMark(g.letter).$2,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Compact optional chips. Selected fill uses the letter color; unselected uses
/// theme-aware surface chips so they stay legible in light and dark moods.
class CompactGradeChips extends StatelessWidget {
  const CompactGradeChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final LetterGrade? selected;
  final ValueChanged<LetterGrade?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final g in LetterGrade.values)
          Expanded(
            child: Center(
              child: SizedBox(
                width: AppLayout.minTap,
                height: AppLayout.minTap,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => onChanged(toggleLetterGrade(selected, g)),
                  child: Center(
                    child: _CompactChip(grade: g, selected: selected == g),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CompactChip extends StatelessWidget {
  const _CompactChip({required this.grade, required this.selected});

  final LetterGrade grade;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final colors = colorsForMark(grade.letter);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.$1 : tokens.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? tokens.ink : tokens.borderColor,
          width: selected ? 2 : 1,
        ),
      ),
      child: Text(
        grade.letter,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: selected ? colors.$2 : tokens.muted,
          height: 1,
        ),
      ),
    );
  }
}

/// Optional rows under overall. Always visible immediately in a recessed inset
/// panel with a clear optional cue. Tea / Taste / Price always; Toppings last
/// and only when at least one topping is selected. Skip stays null.
class SubratingBlock extends StatelessWidget {
  const SubratingBlock({
    super.key,
    required this.tea,
    required this.toppings,
    required this.taste,
    required this.price,
    required this.onChanged,
    this.showToppings = false,
  });

  final LetterGrade? tea;
  final LetterGrade? toppings;
  final LetterGrade? taste;
  final LetterGrade? price;
  final void Function(SubratingKind kind, LetterGrade? value) onChanged;
  final bool showToppings;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
      decoration: BoxDecoration(
        color: tokens.surfaceAlt.withValues(alpha: tokens.isDark ? 0.55 : 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  border: Border.all(color: tokens.borderColor),
                ),
                child: Text(
                  tr(context, (l) => l.optionalTag, 'Optional'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.muted,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(context, (l) => l.subratingSkipHint, kSubratingSkipHint),
                  style: TextStyle(color: tokens.muted, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _SubratingRow(
            kind: SubratingKind.tea,
            selected: tea,
            onChanged: onChanged,
          ),
          _SubratingRow(
            kind: SubratingKind.taste,
            selected: taste,
            onChanged: onChanged,
          ),
          _SubratingRow(
            kind: SubratingKind.price,
            selected: price,
            onChanged: onChanged,
          ),
          if (showToppings)
            _SubratingRow(
              kind: SubratingKind.toppings,
              selected: toppings,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}

String _subratingLabel(BuildContext context, SubratingKind kind) {
  switch (kind) {
    case SubratingKind.tea:
      return tr(context, (l) => l.subratingTea, kind.label);
    case SubratingKind.toppings:
      return tr(context, (l) => l.subratingToppings, kind.label);
    case SubratingKind.taste:
      return tr(context, (l) => l.subratingTaste, kind.label);
    case SubratingKind.price:
      return tr(context, (l) => l.subratingPrice, kind.label);
  }
}

class _SubratingRow extends StatelessWidget {
  const _SubratingRow({
    required this.kind,
    required this.selected,
    required this.onChanged,
  });

  final SubratingKind kind;
  final LetterGrade? selected;
  final void Function(SubratingKind kind, LetterGrade? value) onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              _subratingLabel(context, kind),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected != null ? tokens.ink : tokens.muted,
              ),
            ),
          ),
          Expanded(
            child: CompactGradeChips(
              selected: selected,
              onChanged: (value) => onChanged(kind, value),
            ),
          ),
        ],
      ),
    );
  }
}

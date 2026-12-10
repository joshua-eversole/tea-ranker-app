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
    return Row(
      children: [
        for (final g in LetterGrade.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: AspectRatio(
                aspectRatio: 1,
                child: Material(
                  color: colorsForMark(g.letter).$1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: selected == g ? AppColors.boba : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => onPick(g),
                    child: Center(
                      child: Text(
                        g.letter,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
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
      ],
    );
  }
}

/// Compact optional chips. Selected fill uses the letter color; rest is seed.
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
    final colors = colorsForMark(grade.letter);
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.$1 : AppColors.seed,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.boba : AppColors.seed,
          width: selected ? 2 : 1,
        ),
      ),
      child: Text(
        grade.letter,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: selected ? colors.$2 : AppColors.boba,
          height: 1,
        ),
      ),
    );
  }
}

/// Optional rows under overall. Tea / Taste / Price always; Toppings last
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          tr(context, (l) => l.subratingSkipHint, kSubratingSkipHint),
          style: const TextStyle(color: AppColors.chocolate, fontSize: 12),
        ),
        const SizedBox(height: 4),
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
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              _subratingLabel(context, kind),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppColors.chocolate,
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

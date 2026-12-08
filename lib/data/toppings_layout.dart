import 'models.dart';

const kShowMoreChipLabel = 'Show more';
const kLoggerChipSpacing = 8.0;

Map<String, int> toppingJoinCounts(Iterable<DrinkEntryRow> entries) {
  final counts = <String, int>{};
  for (final entry in entries) {
    for (final topping in entry.toppings) {
      counts[topping.id] = (counts[topping.id] ?? 0) + 1;
    }
  }
  return counts;
}

/// Popular chips in constant order, only when the catalog has that name.
List<ToppingRow> popularToppingsPresent(Iterable<ToppingRow> catalog) {
  final byName = <String, ToppingRow>{};
  for (final topping in catalog) {
    byName.putIfAbsent(topping.name.trim().toLowerCase(), () => topping);
  }
  return [
    for (final name in loggerPopularToppingNames)
      if (byName[name.toLowerCase()] != null) byName[name.toLowerCase()]!,
  ];
}

/// Extras ranked by times added (join count), then name.
List<ToppingRow> extraToppingsRanked({
  required Iterable<ToppingRow> catalog,
  required Map<String, int> joinCounts,
}) {
  final extras = [
    for (final topping in catalog)
      if (isLoggerExtraTopping(topping)) topping,
  ];
  extras.sort((a, b) {
    final byCount = (joinCounts[b.id] ?? 0).compareTo(joinCounts[a.id] ?? 0);
    if (byCount != 0) return byCount;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return extras;
}

class LoggerExtrasPack {
  const LoggerExtrasPack({
    required this.line1,
    required this.line2,
    required this.overflow,
  });

  final List<int> line1;
  final List<int> line2;
  final bool overflow;

  List<int> get visible => [...line1, ...line2];
}

/// Pack extras into two lines. When they (plus Add new) fit, [overflow] is
/// false and Show more is omitted. Otherwise line 2 reserves Show more + Add new.
LoggerExtrasPack packLoggerExtras({
  required List<double> widths,
  required double maxWidth,
  double spacing = kLoggerChipSpacing,
  required double showMoreWidth,
  required double addNewWidth,
}) {
  if (maxWidth <= 0) {
    return const LoggerExtrasPack(line1: [], line2: [], overflow: false);
  }

  final trial = _packLines(
    widths: [...widths, addNewWidth],
    maxWidth: maxWidth,
    spacing: spacing,
    maxLines: 2,
    line2Reserved: 0,
  );
  if (trial.placed == widths.length + 1) {
    return LoggerExtrasPack(
      line1: _withoutSentinel(trial.lineAt(0), widths.length),
      line2: _withoutSentinel(trial.lineAt(1), widths.length),
      overflow: false,
    );
  }

  final overflowPack = _packLines(
    widths: widths,
    maxWidth: maxWidth,
    spacing: spacing,
    maxLines: 2,
    line2Reserved: showMoreWidth + spacing + addNewWidth,
  );
  return LoggerExtrasPack(
    line1: overflowPack.lineAt(0),
    line2: overflowPack.lineAt(1),
    overflow: overflowPack.placed < widths.length,
  );
}

List<int> _withoutSentinel(List<int> line, int sentinelIndex) {
  return [for (final i in line) if (i < sentinelIndex) i];
}

class _PackedLines {
  _PackedLines(this.lines);

  final List<List<int>> lines;

  int get placed {
    var n = 0;
    for (final line in lines) {
      n += line.length;
    }
    return n;
  }

  List<int> lineAt(int index) {
    if (index < 0 || index >= lines.length) return const [];
    return List<int>.from(lines[index]);
  }
}

_PackedLines _packLines({
  required List<double> widths,
  required double maxWidth,
  required double spacing,
  required int maxLines,
  required double line2Reserved,
}) {
  final lines = <List<int>>[];
  if (widths.isEmpty || maxLines <= 0) return _PackedLines(lines);

  var line = <int>[];
  var used = 0.0;
  var lineIndex = 0;

  double reservedFor(int index) => index == 1 ? line2Reserved : 0;

  void commitLine() {
    if (line.isEmpty) return;
    lines.add(line);
    line = <int>[];
    used = 0;
    lineIndex++;
  }

  var i = 0;
  while (i < widths.length) {
    if (lineIndex >= maxLines) break;
    final w = widths[i];
    final reserved = reservedFor(lineIndex);
    final capacity = maxWidth - reserved;
    final need = used == 0 ? w : used + spacing + w;
    final fits = need <= capacity + 0.01;

    if (used == 0) {
      line.add(i);
      if (!fits) {
        commitLine();
      } else {
        used = w;
      }
      i++;
      continue;
    }

    if (fits) {
      line.add(i);
      used = need;
      i++;
      continue;
    }

    commitLine();
  }
  if (line.isNotEmpty && lines.length < maxLines) {
    lines.add(line);
  }
  return _PackedLines(lines);
}

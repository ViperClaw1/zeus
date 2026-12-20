import 'package:zeus_core/zeus_core.dart';

/// «Самое тихое время»: the longest run of hours with the least energy among
/// the ones already over by [now]; null when nothing was charged.
({DateTime from, DateTime to})? quietTime(
  List<StatsBucket> hours,
  DateTime now,
) {
  const hour = Duration(hours: 1);
  final over = [
    for (final b in hours)
      if (!b.from.add(hour).isAfter(now)) b,
  ];
  if (over.every((b) => b.energyWh == 0)) return null;
  final least = over.map((b) => b.energyWh).reduce((a, b) => a < b ? a : b);
  var best = (start: 0, length: 0);
  var start = 0;
  for (final (i, b) in over.indexed) {
    if (b.energyWh != least) {
      start = i + 1;
    } else if (i + 1 - start > best.length) {
      best = (start: start, length: i + 1 - start);
    }
  }
  final from = over[best.start].from;
  return (from: from, to: from.add(hour * best.length));
}

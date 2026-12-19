import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_ui/zeus_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<num> values, {int? current}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ZeusBarChart(
              bars: [
                for (final (i, v) in values.indexed)
                  ZeusBar(value: v, label: 'd${i + 1}', tooltip: 't${i + 1}'),
              ],
              axisLabel: (v) => 'y${v.round()}',
              average: 150,
              averageLabel: 'avg',
              current: current,
            ),
          ),
        ),
      );

  double barHeight(WidgetTester tester, String tooltip) => tester
      .getSize(
        find.descendant(
          of: find.byTooltip(tooltip),
          matching: find.byType(DecoratedBox),
        ),
      )
      .height;

  test('grid step: 1, 2, 5 × 10ⁿ; no data → 1', () {
    expect(ZeusBarChart.gridStep(300), 100);
    expect(ZeusBarChart.gridStep(286), 100);
    expect(ZeusBarChart.gridStep(310), 200);
    expect(ZeusBarChart.gridStep(1200), 500);
    expect(ZeusBarChart.gridStep(0), 1);
  });

  testWidgets('bars share one scale from zero', (tester) async {
    await pump(tester, [100, 200, 0, 300]);
    final unit = barHeight(tester, 't1');
    expect(unit, greaterThan(0));
    expect(barHeight(tester, 't2'), moreOrLessEquals(unit * 2, epsilon: 0.1));
    expect(barHeight(tester, 't4'), moreOrLessEquals(unit * 3, epsilon: 0.1));
    expect(barHeight(tester, 't3'), 0);
    for (final y in ['y0', 'y100', 'y200', 'y300', 'avg']) {
      expect(find.text(y), findsOneWidget);
    }
  });

  testWidgets('a month: labels are thinned, the current one stays', (
    tester,
  ) async {
    await pump(tester, List.filled(31, 1), current: 18);
    expect(find.text('d1'), findsOneWidget);
    expect(find.text('d2'), findsNothing);
    expect(find.text('d19'), findsOneWidget);
  });

  testWidgets('all zeros do not break the scale', (tester) async {
    await pump(tester, [0, 0]);
    expect(barHeight(tester, 't1'), 0);
    expect(tester.takeException(), isNull);
  });
}

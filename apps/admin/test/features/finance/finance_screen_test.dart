import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

const _xlsx =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

void main() {
  Future<void> open(WidgetTester tester, FakeFinanceRepository finance) =>
      pumpAdmin(
        tester,
        signedIn: true,
        role: Role.accountant,
        finance: finance,
      );

  testWidgets('month by default: tiles, chart, income by station', (
    tester,
  ) async {
    final finance = FakeFinanceRepository();
    await open(tester, finance);

    expect(finance.calls, containsAll(['month null', 'day null']));
    expect(find.text('Общий доход за месяц'), findsOneWidget);
    // 30 bars × 1 000 ₸: the month and «today» tiles, over the chart.
    expect(find.text(formatTenge(3000000)), findsNWidgets(3));
    // Revenue and energy tiles, the chart.
    expect(find.text('+50% к прошлому месяцу'), findsNWidgets(3));
    expect(find.text('01.11.2026 — 30.11.2026'), findsOneWidget);
    expect(find.text('Среднее в день'), findsOneWidget);
    expect(find.byType(ZeusBarChart), findsOneWidget);
    expect(find.textContaining('ZEUS #1 · '), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('top five, «Все станции» opens the rest and back', (
    tester,
  ) async {
    await open(tester, FakeFinanceRepository());
    expect(find.textContaining('ZEUS #5 · '), findsOneWidget);
    expect(find.textContaining('ZEUS #6 · '), findsNothing);

    await tester.ensureVisible(find.text('Все станции'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Все станции'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ZEUS #6 · '), findsOneWidget);
    await tester.tap(find.text('Топ-5'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ZEUS #6 · '), findsNothing);
  });

  testWidgets('period chip and a picked day go to the API', (tester) async {
    final finance = FakeFinanceRepository();
    await open(tester, finance);
    finance.calls.clear();

    await tester.tap(find.text('Год'));
    await tester.pumpAndSettle();
    expect(finance.calls, ['year null']);
    expect(find.text('Среднее в месяц'), findsOneWidget);

    await tester.tap(find.byKey(const Key('period-dates')));
    await tester.pumpAndSettle();
    // The first of the current month is never in the future.
    await tester.tap(find.text('1'));
    await tester.tap(find.text('ОК'));
    await tester.pumpAndSettle();
    final now = almatyTime(DateTime.now());
    expect(finance.calls.last, 'year ${DateTime(now.year, now.month)}');
  });

  testWidgets('a period without revenue says so instead of the chart', (
    tester,
  ) async {
    await open(
      tester,
      FakeFinanceRepository(
        stats: (_) => networkStats(days: List.filled(30, 0), previous: 0),
      ),
    );
    expect(find.text('За этот период дохода нет'), findsOneWidget);
    expect(find.byType(ZeusBarChart), findsNothing);
    expect(find.textContaining('к прошлому месяцу'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error → message, «Повторить» loads again', (tester) async {
    final finance = FakeFinanceRepository()..failure = const NetworkFailure();
    await open(tester, finance);
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Выбрать дату'), findsOneWidget);

    finance.failure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorView), findsNothing);
    expect(find.byType(ZeusBarChart), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('fits a narrow desktop window and a day by hours', (
    tester,
  ) async {
    await open(
      tester,
      FakeFinanceRepository(
        stats: (_) => networkStats(
          period: StatsPeriod.day,
          days: List.filled(24, 12345),
        ),
      ),
    );
    tester.view.physicalSize = const Size(1280, 720);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Среднее в час'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
  });

  testWidgets('«Экспорт в Excel»: the shown month, both days; error snackbar', (
    tester,
  ) async {
    final finance = FakeFinanceRepository();
    final saved = <String>[];
    await pumpAdmin(
      tester,
      signedIn: true,
      role: Role.accountant,
      finance: finance,
      saver: (name, bytes, mime) => saved.add('$name ${bytes.length} $mime'),
    );
    await tester.tap(find.text('Экспорт в Excel'));
    await tester.pumpAndSettle();
    expect(finance.reports, ['2026-11-01 2026-11-30']);
    expect(saved, [
      'zeus-report-2026-11-01-2026-11-30.xlsx 3 $_xlsx',
    ]);

    finance.reportFailure = const NetworkFailure();
    await tester.tap(find.text('Экспорт в Excel'));
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

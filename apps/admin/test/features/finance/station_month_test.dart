import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  /// The customer's example: 600 000 ₸ revenue, rate 50 %, November 2026.
  Future<FakeFinanceRepository> open(
    WidgetTester tester, {
    List<OpexItem> opex = const [],
    int? rateBp = 5000,
    AppFailure? monthFailure,
  }) async {
    final finance = FakeFinanceRepository()
      ..opex = [...opex]
      ..rateBp = rateBp
      ..monthFailure = monthFailure;
    await pumpAdmin(
      tester,
      signedIn: true,
      role: Role.accountant,
      finance: finance,
    );
    await tester.ensureVisible(find.textContaining('ZEUS #1 · '));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('ZEUS #1 · '));
    await tester.pumpAndSettle();
    finance.calls.clear();
    return finance;
  }

  const rent = OpexItem(id: 'o1', item: 'Реклама', amount: 20000000);
  Finder close() => find.widgetWithText(ZeusAdminButton, 'Закрыть месяц');
  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<ZeusAdminButton>(button).onPressed != null;

  test('what blocks closing; 10 minutes after the month', () {
    StationMonth month({int? rateBp = 5000, List<OpexItem> opex = const []}) =>
        StationMonth(
          revenue: 0,
          opex: opex,
          opexTotal: 0,
          shareBase: 0,
          rateBp: rateBp,
          share: 0,
          closedAt: null,
        );
    final december = DateTime.utc(2026, 12);
    final over = DateTime.utc(2027, 1, 1, 0, 10);
    CloseBlock? block(StationMonth m, DateTime now) =>
        m.closeBlock(december, now);

    expect(block(month(rateBp: null), over), CloseBlock.zeusStation);
    expect(
      block(month(opex: [rent]), over.subtract(const Duration(minutes: 1))),
      CloseBlock.monthRunning,
    );
    expect(block(month(), over), CloseBlock.noOpex);
    expect(block(month(opex: [rent]), over), isNull);
  });

  test('months step over the year', () {
    expect(monthKey(nextMonth(DateTime.utc(2026, 12))), '2027-01');
    expect(monthKey(previousMonth(DateTime.utc(2027))), '2026-12');
  });

  testWidgets('add opex in tiyn → share recounted, fields cleared', (
    tester,
  ) async {
    final finance = await open(tester);
    expect(find.text('Ноябрь 2026'), findsOneWidget);
    expect(find.text('Предварительно'), findsOneWidget);
    expect(enabled(tester, close()), isFalse);
    expect(find.textContaining('Внесите расходы'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('opex-item')), ' Реклама ');
    await tester.enterText(find.byKey(const Key('opex-amount')), '1,234');
    await tester.pumpAndSettle();
    expect(find.textContaining('не больше двух знаков'), findsOneWidget);
    final add = find.widgetWithText(ZeusAdminButton, 'Добавить');
    expect(enabled(tester, add), isFalse);

    await tester.enterText(
      find.byKey(const Key('opex-amount')),
      '200 000,50',
    );
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(finance.calls, [
      'add s1 2026-11 Реклама 20000050',
      'get s1 2026-11',
    ]);
    expect(find.text('Реклама'), findsOneWidget);
    expect(find.text(formatTenge(19999975, withTiyn: true)), findsOneWidget);
    expect(enabled(tester, close()), isTrue);
  });

  testWidgets('a cut request: error, the month re-read, the fields kept', (
    tester,
  ) async {
    final finance = await open(tester);
    finance.changeFailure = const NetworkFailure();
    await tester.enterText(find.byKey(const Key('opex-item')), 'Реклама');
    await tester.enterText(find.byKey(const Key('opex-amount')), '100');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ZeusAdminButton, 'Добавить'));
    await tester.pumpAndSettle();
    expect(finance.calls.last, 'get s1 2026-11');
    expect(find.text('100'), findsOneWidget);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);
  });

  testWidgets('delete asks first', (tester) async {
    final finance = await open(tester, opex: [rent]);
    await tester.tap(find.byTooltip('Удалить статью'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(finance.calls, isEmpty);

    await tester.tap(find.byTooltip('Удалить статью'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(finance.calls, ['delete s1 2026-11 o1', 'get s1 2026-11']);
    expect(find.text('Расходов за месяц ещё нет'), findsOneWidget);
  });

  testWidgets('close: fresh numbers in the confirm, then read-only', (
    tester,
  ) async {
    final finance = await open(tester, opex: [rent]);
    // Someone added opex since the panel opened.
    finance.opex.add(
      const OpexItem(id: 'o2', item: 'Уборка', amount: 10000000),
    );
    await tester.tap(close());
    await tester.pumpAndSettle();
    expect(finance.calls, ['get s1 2026-11']);
    // (600 000 − 300 000) × 50 %.
    expect(
      find.textContaining('ZEUS #1: партнёру будет начислено 150\u00A0000'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Закрыть месяц').last);
    await tester.pumpAndSettle();
    expect(finance.calls, contains('close s1 2026-11'));
    expect(find.text('Закрыт 05.12.2026'), findsOneWidget);
    expect(find.byKey(const Key('opex-item')), findsNothing);
    expect(find.byTooltip('Удалить статью'), findsNothing);
    expect(close(), findsNothing);
  });

  testWidgets('closed by someone else meanwhile → says so', (tester) async {
    final finance = await open(tester, opex: [rent]);
    finance.changeFailure = const MonthClosedFailure();
    await tester.tap(find.byTooltip('Удалить статью'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Месяц уже закрыт'), findsOneWidget);
  });

  testWidgets('a ZEUS station has no share and nothing to close', (
    tester,
  ) async {
    await open(tester, rateBp: null);
    expect(find.text('Доля партнёра'), findsNothing);
    expect(close(), findsNothing);
    expect(find.textContaining('Станция ZEUS'), findsOneWidget);
  });

  testWidgets('months: back, forward no further than the current one', (
    tester,
  ) async {
    final finance = await open(tester, opex: [rent]);
    await tester.tap(find.byTooltip('Предыдущий месяц'));
    await tester.pumpAndSettle();
    expect(finance.calls.single, 'get s1 2026-10');

    Finder next() => find.byTooltip('Следующий месяц');
    IconButton button() => tester.widget(
      find.ancestor(of: next(), matching: find.byType(IconButton)).first,
    );
    while (button().onPressed != null) {
      await tester.tap(next());
      await tester.pumpAndSettle();
    }
    final now = monthKey(almatyTime(DateTime.now()));
    expect(finance.calls.last, 'get s1 $now');
    expect(enabled(tester, close()), isFalse);
    expect(find.textContaining('после окончания месяца'), findsOneWidget);
  });

  testWidgets('not loaded → message, «Повторить»', (tester) async {
    final finance = await open(tester, monthFailure: const NetworkFailure());
    expect(find.byType(ErrorView), findsOneWidget);
    expect(close(), findsNothing);
    finance.monthFailure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Предварительно'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../helpers.dart';

Future<FakeStationsRepository> _open(
  WidgetTester tester, {
  FakeAudit? audit,
}) async {
  final stations = FakeStationsRepository([
    station(),
    station(id: 's2', number: 'ZEUS #25'),
    station(id: 's3', number: 'ZEUS #26', price: 2200),
  ]);
  final c = await pumpAdmin(
    tester,
    signedIn: true,
    stations: stations,
    audit: audit,
  );
  c.read(routerProvider).go('/settings');
  await tester.pumpAndSettle();
  return stations;
}

Finder _apply() => find.widgetWithText(ZeusAdminButton, 'Применить');

void main() {
  testWidgets('tariffs: tick stations, one new price for them', (
    tester,
  ) async {
    final stations = await _open(tester);
    expect(find.text('Тарифы станций'), findsOneWidget);
    expect(find.text('19,50\u00A0₸/кВт·ч'), findsNWidgets(2));
    final change = find.widgetWithText(ZeusAdminButton, 'Изменить цену (0)');
    expect(tester.widget<ZeusAdminButton>(change).onPressed, isNull);

    await tester.tap(find.text('ZEUS #24 · Манаса'));
    await tester.tap(find.text('ZEUS #25 · Манаса'));
    await tester.pump();
    await tester.tap(find.text('Изменить цену (2)'));
    await tester.pumpAndSettle();
    // Both cost the same: it is the start.
    expect(find.text('19,50'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('price')), '0');
    await tester.pump();
    expect(tester.widget<ZeusAdminButton>(_apply()).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('price')), '21');
    await tester.pump();
    await tester.tap(_apply());
    await tester.pumpAndSettle();

    expect(stations.prices, ['s1,s2 2100']);
    expect(find.text('21\u00A0₸/кВт·ч'), findsNWidgets(2));
    expect(find.text('Цена изменена'), findsOneWidget);
    expect(find.text('Изменить цену (0)'), findsOneWidget);
  });

  testWidgets('tariffs: a failure stays in the dialog', (tester) async {
    final stations = await _open(tester);
    stations.failure = const NetworkFailure();
    await tester.tap(find.byTooltip('Выбрать все'));
    await tester.pump();
    await tester.tap(find.text('Изменить цену (3)'));
    await tester.pumpAndSettle();
    // Different prices: nothing to start from.
    expect(find.text('19,50'), findsNothing);
    await tester.enterText(find.byKey(const Key('price')), '20');
    await tester.pump();
    await tester.tap(_apply());
    await tester.pumpAndSettle();
    expect(stations.prices, ['s1,s2,s3 2000']);
    expect(_apply(), findsOneWidget);
  });

  testWidgets('«История цены» opens the journal narrowed to the station', (
    tester,
  ) async {
    final audit = FakeAudit([
      anEntry(),
      anEntry(id: 'a2', entityId: 's2', entityName: 'ZEUS #25'),
    ]);
    await _open(tester, audit: audit);
    await tester.tap(find.byTooltip('История цены').first);
    await tester.pumpAndSettle();

    expect(audit.calls.last, 'station null s1 null null null');
    expect(find.text('Что: ZEUS #24'), findsOneWidget);
    expect(find.text('Цена изменена'), findsOneWidget);
    expect(find.text('pricePerKwh: 19\u00A0₸ → 20\u00A0₸'), findsOneWidget);

    await tester.tap(find.byTooltip('Сбросить фильтр'));
    await tester.pumpAndSettle();
    expect(audit.calls.last, 'station null null null null null');
    expect(find.text('Цена изменена'), findsNWidgets(2));
  });

  testWidgets('journal: groups, «кто» filter, «Показать ещё»', (tester) async {
    final audit = FakeAudit([
      anEntry(),
      anEntry(
        id: 'a2',
        action: 'user.create',
        actorId: 'admin2',
        actorName: null,
        entityId: 'u1',
        before: null,
        after: const {'role': 'client'},
      ),
      anEntry(id: 'a3', action: 'station.reset'),
    ]);
    await _open(tester, audit: audit);
    await tester.tap(find.text('Журнал действий'));
    await tester.pumpAndSettle();
    expect(find.text('Пользователь добавлен'), findsOneWidget);
    expect(find.text('Удалён'), findsOneWidget);
    expect(find.text('Перезагрузка'), findsNothing);

    await tester.tap(find.text('Показать ещё'));
    await tester.pumpAndSettle();
    expect(audit.calls.last, endsWith(' a2'));
    expect(find.text('Перезагрузка'), findsOneWidget);
    expect(find.text('Показать ещё'), findsNothing);

    await tester.tap(find.widgetWithText(ZeusTabChip, 'Пользователи'));
    await tester.pumpAndSettle();
    expect(audit.calls.last, 'user null null null null null');
    expect(find.text('Цена изменена'), findsNothing);

    await tester.tap(find.widgetWithText(ZeusTabChip, 'Все'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rin').first);
    await tester.pumpAndSettle();
    expect(audit.calls.last, 'null admin1 null null null null');
    expect(find.text('Кто: Rin'), findsOneWidget);
    expect(find.text('Пользователь добавлен'), findsNothing);
  });

  testWidgets('journal: a failure → «Повторить»', (tester) async {
    final audit = FakeAudit()..failure = const NetworkFailure();
    await _open(tester, audit: audit);
    await tester.tap(find.text('Журнал действий'));
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);

    audit.failure = null;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Цена изменена'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  final network = [
    for (var i = 0; i < 9; i++) station(id: 'on$i', number: 'ZEUS #0$i'),
    station(
      id: 'ch',
      number: 'ZEUS #10',
      connectors: [ConnectorStatus.charging, ConnectorStatus.available],
    ),
    station(id: 'off', number: 'ZEUS #11', online: false),
    station(
      id: 'err',
      number: 'ZEUS #12',
      address: 'ул. Абая, 5',
      connectors: [ConnectorStatus.faulted],
      partnerId: 'p1',
    ),
  ];

  testWidgets('KPI, row texts and the sidebar counter', (tester) async {
    await pumpAdmin(
      tester,
      signedIn: true,
      stations: FakeStationsRepository(network),
    );
    // Total; active = online + charging, 1 charging; faulty = error + offline.
    expect(find.widgetWithText(ZeusKpiTile, '12'), findsOneWidget);
    expect(find.widgetWithText(ZeusKpiTile, '10'), findsOneWidget);
    expect(find.text('1 заряжает'), findsOneWidget);
    expect(find.widgetWithText(ZeusKpiTile, '2'), findsOneWidget);
    expect(find.text('Показано 8 из 12 станций'), findsOneWidget);
    expect(find.text('1 / 1'), findsWidgets);
    expect(find.text('120 кВт'), findsWidgets);
    expect(find.text('19,50 ₸/кВт·ч'), findsWidgets);
  });

  testWidgets('tabs filter by status; pages switch', (tester) async {
    await pumpAdmin(
      tester,
      signedIn: true,
      stations: FakeStationsRepository(network),
    );
    expect(find.text('ZEUS #12'), findsNothing); // page 2
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #12'), findsOneWidget);
    expect(find.text('Показано 4 из 12 станций'), findsOneWidget);

    await tester.tap(find.widgetWithText(ZeusTabChip, 'Ошибка'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #12'), findsOneWidget);
    expect(find.text('ZEUS #11'), findsNothing);
    expect(find.text('Партнёр'), findsOneWidget);
    expect(find.text('Показано 1 из 1 станции'), findsOneWidget);
  });

  testWidgets('topbar search narrows rows and tab counters', (tester) async {
    await pumpAdmin(
      tester,
      signedIn: true,
      stations: FakeStationsRepository(network),
    );
    await tester.enterText(find.byType(TextField), 'абая');
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #12'), findsOneWidget);
    expect(find.text('ZEUS #00'), findsNothing);

    await tester.enterText(find.byType(TextField), 'нет такой');
    await tester.pumpAndSettle();
    expect(find.text('Станции не найдены'), findsOneWidget);
  });

  group('reset', () {
    Future<FakeStationsRepository> confirm(
      WidgetTester tester, {
      ({CommandResult result, String? reason})? outcome,
      AppFailure? failure,
    }) async {
      // The list knows no charges; the fresh GET does.
      final repo = FakeStationsRepository()
        ..fresh = station(
          charges: [
            ActiveCharge(
              connector: 1,
              startedAt: DateTime.now().subtract(const Duration(minutes: 24)),
            ),
          ],
        );
      if (outcome != null) repo.outcome = outcome;
      repo.failure = failure;
      await pumpAdmin(tester, signedIn: true, stations: repo);
      await tester.tap(find.widgetWithText(ZeusAdminButton, 'Перезагрузить'));
      await tester.pumpAndSettle();
      expect(find.text('Перезагрузить ZEUS #24?'), findsOneWidget);
      expect(
        find.textContaining(
          'Сейчас идёт 1 зарядка (коннектор 1, 24 мин) — она будет '
          'завершена, клиент получит чек.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Перезагрузить').last);
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('cancel sends nothing', (tester) async {
      final repo = FakeStationsRepository();
      await pumpAdmin(tester, signedIn: true, stations: repo);
      await tester.tap(find.widgetWithText(ZeusAdminButton, 'Перезагрузить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(repo.resets, isEmpty);
    });

    testWidgets('accepted', (tester) async {
      final repo = await confirm(tester);
      expect(repo.resets, ['s1']);
      expect(find.text('ZEUS #24 перезагружается'), findsOneWidget);
    });

    testWidgets('rejected shows the reason', (tester) async {
      await confirm(
        tester,
        outcome: (result: CommandResult.rejected, reason: 'NotSupported'),
      );
      expect(
        find.text('ZEUS #24: станция отказала (NotSupported)'),
        findsOneWidget,
      );
    });

    testWidgets('timeout', (tester) async {
      await confirm(
        tester,
        outcome: (result: CommandResult.failed, reason: 'timeout'),
      );
      expect(
        find.text('ZEUS #24: станция не ответила, попробуйте позже'),
        findsOneWidget,
      );
    });

    testWidgets('409 station_offline', (tester) async {
      await confirm(tester, failure: const StationOfflineFailure());
      expect(find.text('Станция не на связи'), findsOneWidget);
    });
  });

  group('«Вкл»', () {
    testWidgets('off → «Выключена», tab «Выключены»; on again', (tester) async {
      final repo = FakeStationsRepository();
      await pumpAdmin(tester, signedIn: true, stations: repo);
      await tester.tap(find.byType(ZeusAdminSwitch));
      await tester.pumpAndSettle();
      expect(repo.toggles, ['s1 false']);
      expect(
        find.widgetWithText(ZeusStatusChip, 'Выключена'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ZeusTabChip, 'Выключены'));
      await tester.pumpAndSettle();
      expect(find.text('ZEUS #24'), findsOneWidget);

      await tester.tap(find.byType(ZeusAdminSwitch));
      await tester.pumpAndSettle();
      expect(repo.toggles, ['s1 false', 's1 true']);
      expect(find.text('ZEUS #24'), findsNothing); // left the tab
    });

    testWidgets('failure → snackbar, row unchanged', (tester) async {
      final repo = FakeStationsRepository()
        ..failure = const StationOfflineFailure();
      await pumpAdmin(tester, signedIn: true, stations: repo);
      await tester.tap(find.byType(ZeusAdminSwitch));
      await tester.pumpAndSettle();
      expect(find.text('Станция не на связи'), findsOneWidget);
      expect(find.widgetWithText(ZeusStatusChip, 'Онлайн'), findsOneWidget);
    });
  });
}

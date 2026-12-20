import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/router.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(ZeusAdminButton, label).last);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<ZeusAdminButton>(
            find.widgetWithText(ZeusAdminButton, label).last,
          )
          .onPressed !=
      null;

  Future<void> choose(WidgetTester tester, String key, String item) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  testWidgets('new station: three steps, a partner, then its page', (
    tester,
  ) async {
    final repo = FakeStationsRepository();
    final container = await pumpAdmin(tester, signedIn: true, stations: repo);
    await press(tester, 'Добавить станцию');
    expect(find.text('Шаг 1 из 3 · Основное'), findsOneWidget);
    expect(enabled(tester, 'Далее · Коннекторы'), isFalse);

    await type(tester, 'station-no', '31');
    await type(tester, 'station-name', 'Абая');
    await type(tester, 'station-point', '95, 10');
    expect(find.textContaining('Широта и долгота'), findsOneWidget);
    await type(tester, 'station-point', '43.2380, 76.9450');
    expect(enabled(tester, 'Далее · Коннекторы'), isTrue);
    // A partner needs a rate.
    await choose(tester, 'station-owner', 'ТОО Вольт');
    expect(enabled(tester, 'Далее · Коннекторы'), isFalse);
    await type(tester, 'station-rate', '12,5');
    await press(tester, 'Далее · Коннекторы');

    expect(enabled(tester, 'Далее · Подключение'), isFalse);
    await type(tester, 'station-price', '120');
    await tester.enterText(
      find.byKey(const ValueKey('connector-power-1')),
      '60',
    );
    await tester.pump();
    await press(tester, 'Добавить коннектор');
    await tester.tap(find.byKey(const ValueKey('connector-type-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Type 2').last);
    await tester.pumpAndSettle();
    await press(tester, 'Далее · Подключение');

    // Nothing typed is lost on the way back.
    await press(tester, 'Назад');
    expect(find.text('№ 2'), findsOneWidget);
    await press(tester, 'Далее · Подключение');

    expect(enabled(tester, 'Создать станцию'), isFalse);
    await type(tester, 'station-ocpp', 'ZEUS 31');
    expect(enabled(tester, 'Создать станцию'), isFalse);
    await type(tester, 'station-ocpp', 'ZEUS-031');

    repo.failure = const StationExistsFailure();
    await press(tester, 'Создать станцию');
    expect(find.textContaining('OCPP ID уже есть'), findsOneWidget);
    repo.failure = null;
    await press(tester, 'Создать станцию');

    final (id, d) = repo.saves.last;
    expect(id, isNull);
    expect((d.stationNo, d.name, d.address), (31, 'Абая', null));
    expect((d.partnerId, d.partnerRateBp), ('p2', 1250));
    expect((d.pricePerKwh, d.idleFeePerMinute), (12000, null));
    expect((d.ocppId, d.barrierPhones), ('ZEUS-031', null));
    expect(
      [for (final c in d.connectors) (c.number, c.type, c.dc, c.powerKw)],
      [(1, ConnectorType.ccs2, true, 60), (2, ConnectorType.type2, false, 60)],
    );
    expect(
      container
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/stations/new',
    );
    expect(find.text('ZEUS #31'), findsOneWidget);
  });

  testWidgets('edit: starts from the fresh station, takes the answer', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      // A partner the list of users no longer has.
      ..drafted = stationDraft(partnerId: 'gone', rateBp: 4000)
      ..partnersFailure = const NetworkFailure();
    final container = await pumpAdmin(tester, signedIn: true, stations: repo);
    container.read(routerProvider).go('/stations/s1');
    await tester.pumpAndSettle();
    await press(tester, 'Редактировать');
    expect(find.text('Не удалось загрузить партнёров'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('station-rate')),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      '40',
    );

    await type(tester, 'station-address', 'ул. Абая, 1');
    // Connector 2 goes away; the last one can't.
    await tester.tap(find.byTooltip('Удалить').last);
    await tester.pumpAndSettle();
    expect(find.text('№ 2'), findsNothing);

    repo.failure = const ConnectorInUseFailure();
    await press(tester, 'Сохранить');
    expect(find.textContaining('уже были зарядки'), findsOneWidget);
    repo.failure = null;
    await press(tester, 'Сохранить');

    final (id, d) = repo.saves.last;
    expect(
      (id, d.address, d.partnerId, d.connectors.length),
      (
        's1',
        'ул. Абая, 1',
        'gone',
        1,
      ),
    );
    expect(find.text('Станции / ZEUS #24 · ул. Абая, 1'), findsOneWidget);
    expect(find.text('Сохранить'), findsNothing);
  });
}

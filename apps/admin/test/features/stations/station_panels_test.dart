import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

/// The switch in the filter panel row titled [title].
Finder switchOf(String title) => find.descendant(
  of: find.widgetWithText(Row, title).first,
  matching: find.byType(ZeusAdminSwitch),
);

void main() {
  final network = [
    station(
      id: 'zeus',
      number: 'ZEUS #01',
      plugs: [
        plug(ConnectorStatus.available),
        plug(ConnectorStatus.charging, type: ConnectorType.gbt, powerKw: 60),
      ],
    ),
    station(
      id: 'partner',
      number: 'ZEUS #02',
      partnerId: 'p1',
      barrier: true,
      plugs: [plug(ConnectorStatus.faulted, type: ConnectorType.type2)],
    ),
    station(id: 'off', number: 'ZEUS #03', online: false),
  ];

  Future<void> pump(WidgetTester tester) => pumpAdmin(
    tester,
    signedIn: true,
    stations: FakeStationsRepository(network),
  );

  bool filterSelected(WidgetTester tester) => tester
      .widget<ZeusAdminIconButton>(
        find.byWidgetPredicate(
          (w) => w is ZeusAdminIconButton && w.icon == ZeusIcons.filter,
        ),
      )
      .selected;

  testWidgets('filter panel: draft count, apply, clear', (tester) async {
    await pump(tester);
    expect(filterSelected(tester), isFalse);

    await tester.tap(find.byTooltip('Фильтры'));
    await tester.pumpAndSettle();
    expect(find.text('Показать 3 станции'), findsOneWidget);
    // Power chips come from the connectors: 60 and 120 kW.
    expect(find.widgetWithText(ZeusFilterChip, '60 кВт'), findsOneWidget);
    expect(find.widgetWithText(ZeusFilterChip, '120 кВт'), findsOneWidget);

    await tester.tap(find.widgetWithText(ZeusFilterChip, 'Партнёры'));
    await tester.pumpAndSettle();
    expect(find.text('Фильтры · 1'), findsOneWidget);
    expect(find.text('Показать 1 станцию'), findsOneWidget);

    await tester.tap(find.text('Показать 1 станцию'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #02'), findsOneWidget);
    expect(find.text('ZEUS #01'), findsNothing);
    expect(filterSelected(tester), isTrue);

    await tester.tap(find.byTooltip('Фильтры'));
    await tester.pumpAndSettle();
    expect(find.text('Фильтры · 1'), findsOneWidget); // the applied filter
    await tester.tap(find.text('Сбросить всё'));
    await tester.pumpAndSettle();
    expect(find.text('Показать 3 станции'), findsOneWidget);
    await tester.tap(find.text('Показать 3 станции'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #01'), findsOneWidget);
    expect(filterSelected(tester), isFalse);
  });

  testWidgets('partner picker, idle fee, hide disabled', (tester) async {
    await pumpAdmin(
      tester,
      signedIn: true,
      stations: FakeStationsRepository([
        station(
          id: 'a',
          number: 'ZEUS #01',
          partnerId: 'p1',
          partnerName: 'Энерджи Плюс',
          idleFee: true,
        ),
        station(
          id: 'b',
          number: 'ZEUS #02',
          partnerId: 'p1',
          partnerName: 'Энерджи Плюс',
        ),
        station(id: 'c', number: 'ZEUS #03', partnerId: 'p2'),
        station(id: 'd', number: 'ZEUS #04', enabled: false),
      ]),
    );
    expect(find.text('Энерджи Плюс'), findsNWidgets(2)); // owner column
    expect(find.text('Партнёр'), findsOneWidget); // no name → fallback

    await tester.tap(find.byTooltip('Фильтры'));
    await tester.pumpAndSettle();
    expect(find.text('Все партнёры'), findsNothing); // only under «Партнёры»
    await tester.tap(find.widgetWithText(ZeusFilterChip, 'Партнёры'));
    await tester.pumpAndSettle();
    expect(find.text('Показать 3 станции'), findsOneWidget);
    await tester.tap(find.text('Все партнёры'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Энерджи Плюс · 2 станции').last);
    await tester.pumpAndSettle();
    expect(find.text('Фильтры · 2'), findsOneWidget);
    expect(find.text('Показать 2 станции'), findsOneWidget);

    await tester.tap(switchOf('Включена плата за простой'));
    await tester.pumpAndSettle();
    expect(find.text('Фильтры · 3'), findsOneWidget);
    expect(find.text('Показать 1 станцию'), findsOneWidget);

    await tester.tap(find.text('Сбросить всё'));
    await tester.pumpAndSettle();
    expect(find.text('Показать 4 станции'), findsOneWidget);
    await tester.tap(switchOf('Показывать выключенные'));
    await tester.pumpAndSettle();
    expect(find.text('Фильтры · 1'), findsOneWidget);
    expect(find.text('Показать 3 станции'), findsOneWidget);
  });

  testWidgets('filter panel: barrier switch; close keeps the old filter', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Фильтры'));
    await tester.pumpAndSettle();
    await tester.tap(switchOf('Есть шлагбаум'));
    await tester.pumpAndSettle();
    expect(find.text('Показать 1 станцию'), findsOneWidget);

    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #01'), findsOneWidget); // draft not applied
  });

  testWidgets('quick view: connectors, tariff, close', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Быстрый просмотр').first);
    await tester.pumpAndSettle();
    expect(find.text('пр. Манаса, 101 · DC 120 кВт'), findsOneWidget);
    expect(find.text('Заряжает · 1 из 2'), findsOneWidget);
    expect(find.text('На связи'), findsOneWidget);
    expect(find.text('1 · CCS2 · 120 кВт'), findsOneWidget);
    expect(find.text('2 · GB/T · 60 кВт'), findsOneWidget);
    expect(find.text('Свободен'), findsOneWidget);
    expect(find.textContaining('₸/кВт·ч'), findsNWidgets(4)); // 3 rows + view
    expect(find.textContaining('не на связи'), findsNothing);

    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('1 · CCS2 · 120 кВт'), findsNothing);
  });

  testWidgets('quick view of an offline station shows the banner', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Быстрый просмотр').last);
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #03 не на связи'), findsOneWidget);
    expect(find.text('На связи'), findsNothing);
  });
}

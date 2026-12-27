import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/station_screen.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import '../../helpers.dart';
import 'fixtures.dart';

class DetailsRepository implements StationsRepository {
  DetailsRepository(this.result);

  /// [StationDetails] or an [AppFailure] to throw.
  final Object result;

  @override
  Future<StationDetails> details(String id) async {
    if (result case final AppFailure f) throw f;
    return result as StationDetails;
  }

  @override
  Future<List<Station>> list() async => const [];
}

/// The map list; [emit] stands in for a WS `station.status`.
class LiveStations extends StationsController {
  LiveStations(this.initial);

  final List<Station> initial;

  @override
  Future<List<Station>> build() async => initial;

  void emit(List<Station> list) => state = AsyncData(list);
}

StationDetails details(Station s, {List<String>? barrier}) => StationDetails(
  station: s,
  photos: const [],
  pricePerKwh: 1950,
  barrierPhones: barrier,
);

/// Free DC CCS2 and free GB/T, busy Type 2.
Station twoFree({bool online = true}) => station(
  online: online,
  connectors: [
    connector(),
    connector(
      id: 'c2',
      type: ConnectorType.type2,
      status: ConnectorStatus.occupied,
      ocpp: 2,
    ),
    connector(id: 'c3', type: ConnectorType.gbt, ocpp: 3),
  ],
);

Future<LiveStations> pumpCard(
  WidgetTester tester,
  Object result, {
  int? connector,
  Locale locale = const Locale('ru'),
}) async {
  final live = LiveStations([
    if (result is StationDetails) result.station,
  ]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stationsRepositoryProvider.overrideWithValue(DetailsRepository(result)),
        stationsProvider.overrideWith(() => live),
        stationsSocketProvider.overrideWithValue(null),
        locationRepositoryProvider.overrideWithValue(FakeLocation()),
      ],
      child: MaterialApp.router(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/stations/s1',
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Text('home'),
              routes: [
                GoRoute(
                  path: 'stations/:id',
                  builder: (_, state) => StationScreen(
                    id: state.pathParameters['id']!,
                    connector: connector,
                    startButton: (id) => FilledButton(
                      onPressed: id == null ? null : () {},
                      child: Text('start $id'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return live;
}

Finder get start => find.ancestor(
  of: find.textContaining('start '),
  matching: find.byType(FilledButton),
);

bool enabled(WidgetTester tester, Finder button) =>
    tester.widget<FilledButton>(button).onPressed != null;

void main() {
  testWidgets('Kazakh: a two-line price caption keeps the tiles equal', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(720, 1640)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpCard(
      tester,
      details(twoFree()),
      locale: const Locale('kk'),
    );
    final tiles = find.byType(StationStatTile);
    expect(tiles, findsNWidgets(2));
    expect(tester.getSize(tiles.first).height, greaterThan(70));
    expect(
      tester.getSize(tiles.first).height,
      tester.getSize(tiles.last).height,
    );
  });

  testWidgets('shows power, tariff with tiyn, status and connectors', (
    tester,
  ) async {
    await pumpCard(tester, details(twoFree()));
    expect(find.text('ZEUS #24'), findsOneWidget);
    expect(find.text('Доступна'), findsOneWidget);
    expect(find.text('60 кВт'), findsOneWidget);
    expect(find.text('19,50 ₸'), findsOneWidget);
    expect(find.text('Свободен'), findsNWidgets(2));
    expect(find.text('Занят'), findsOneWidget);
  });

  testWidgets('only a free connector can be picked; then it goes '
      'to the start', (tester) async {
    await pumpCard(tester, details(twoFree()));
    expect(enabled(tester, start), isFalse, reason: 'two free: no default');

    await tester.ensureVisible(find.text('GB/T'));
    await tester.tap(find.text('Type 2'));
    await tester.pump();
    expect(enabled(tester, start), isFalse, reason: 'busy is not pickable');

    await tester.tap(find.text('GB/T'));
    await tester.pump();
    expect(enabled(tester, start), isTrue);

    expect(find.text('start c3'), findsOneWidget);
  });

  testWidgets('QR connector is picked if free, ignored if busy', (
    tester,
  ) async {
    await pumpCard(tester, details(twoFree()), connector: 3);
    expect(enabled(tester, start), isTrue);
    expect(find.text('start c3'), findsOneWidget);

    await pumpCard(tester, details(twoFree()), connector: 2);
    expect(enabled(tester, start), isFalse);
  });

  testWidgets('the only free connector is picked by itself', (tester) async {
    await pumpCard(tester, details(station()));
    expect(enabled(tester, start), isTrue);
  });

  testWidgets('a pick that goes busy over WS is dropped', (tester) async {
    final live = await pumpCard(tester, details(twoFree()));
    await tester.ensureVisible(find.text('CCS2'));
    await tester.tap(find.text('CCS2'));
    await tester.pump();
    expect(enabled(tester, start), isTrue);

    live.emit([
      station(
        connectors: [
          connector(status: ConnectorStatus.charging),
          connector(id: 'c3', type: ConnectorType.gbt),
          connector(id: 'c4', type: ConnectorType.gbt),
        ],
      ),
    ]);
    await tester.pump();
    expect(enabled(tester, start), isFalse);
    expect(find.text('Занят'), findsOneWidget);
  });

  testWidgets('offline station: grey status, start disabled', (tester) async {
    final offline = station(
      online: false,
      connectors: [connector(status: ConnectorStatus.offline)],
    );
    await pumpCard(tester, details(offline));
    expect(find.text('Недоступна'), findsOneWidget);
    expect(find.text('Недоступен'), findsOneWidget, reason: 'offline slot');
    expect(find.text('Нет связи'), findsNothing);
    final button = find.widgetWithText(
      FilledButton,
      'Станция временно недоступна',
    );
    expect(enabled(tester, button), isFalse);
  });

  testWidgets('404 → «Станция не найдена» without retry; back works', (
    tester,
  ) async {
    await pumpCard(tester, const NotFoundFailure());
    expect(find.text('Станция не найдена'), findsOneWidget);
    expect(find.text('Повторить'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  group('barrier', () {
    Future<void> open(WidgetTester tester, List<String> phones) async {
      await pumpCard(tester, details(station(), barrier: phones));
      await tester.tap(find.bySemanticsLabel('Открыть шлагбаум'));
      await tester.pumpAndSettle();
      expect(find.text('Открыть шлагбаум'), findsOneWidget);
    }

    testWidgets('no barrier → no button', (tester) async {
      await pumpCard(tester, details(station()));
      expect(find.bySemanticsLabel('Открыть шлагбаум'), findsNothing);
    });

    testWidgets('one number: formatted, «Позвонить»; «Отмена» closes', (
      tester,
    ) async {
      await open(tester, ['+77001234567']);
      expect(find.text('+7 700 123 45 67'), findsOneWidget);
      expect(find.text('Позвонить'), findsOneWidget);
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Позвонить'), findsNothing);
    });

    testWidgets('several numbers: a row each, no «Позвонить»', (tester) async {
      await open(tester, ['+77001234567', '+77071234567']);
      expect(find.text('+7 700 123 45 67'), findsOneWidget);
      expect(find.text('+7 707 123 45 67'), findsOneWidget);
      expect(find.text('Позвонить'), findsNothing);
    });

    testWidgets('empty list → «Номер будет добавлен позже»', (tester) async {
      await open(tester, []);
      expect(find.text('Номер будет добавлен позже'), findsOneWidget);
      expect(find.text('Позвонить'), findsNothing);
    });
  });
}

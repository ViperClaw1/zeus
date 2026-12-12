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

StationDetails details(Station s) =>
    StationDetails(station: s, photos: const [], pricePerKwh: 1950);

/// Free DC CCS2 and free GB/T, busy Type 2.
Station twoFree({bool online = true}) => station(
  online: online,
  connectors: [
    connector(),
    connector(
      id: 'c2',
      type: ConnectorType.type2,
      status: ConnectorStatus.occupied,
    ),
    connector(id: 'c3', type: ConnectorType.gbt),
  ],
);

Future<LiveStations> pumpCard(WidgetTester tester, Object result) async {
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
        locale: const Locale('ru'),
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
                  builder: (_, state) =>
                      StationScreen(id: state.pathParameters['id']!),
                ),
              ],
            ),
            GoRoute(
              path: '/client/charge',
              builder: (_, state) => Text('charge ${state.uri.query}'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return live;
}

Finder get start => find.widgetWithText(FilledButton, 'Начать зарядку');

bool enabled(WidgetTester tester, Finder button) =>
    tester.widget<FilledButton>(button).onPressed != null;

void main() {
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

  testWidgets('only a free connector can be picked; then start opens the '
      'limit', (tester) async {
    await pumpCard(tester, details(twoFree()));
    expect(enabled(tester, start), isFalse, reason: 'two free: no default');

    await tester.ensureVisible(find.text('GB/T'));
    await tester.tap(find.text('Type 2'));
    await tester.pump();
    expect(enabled(tester, start), isFalse, reason: 'busy is not pickable');

    await tester.tap(find.text('GB/T'));
    await tester.pump();
    expect(enabled(tester, start), isTrue);

    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.text('charge station=s1&connector=c3'), findsOneWidget);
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
    expect(find.text('Нет связи'), findsOneWidget);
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
}

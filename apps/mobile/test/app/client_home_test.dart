import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/client_home_screen.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/stations_map.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../features/charging/fakes.dart';
import '../features/stations/fixtures.dart';
import '../helpers.dart';

class FakeStationsRepository implements StationsRepository {
  @override
  Future<StationDetails> details(String id) => throw UnimplementedError();

  final results = <Object>[];

  @override
  Future<List<Station>> list() async {
    final next = results.removeAt(0);
    if (next is AppFailure) throw next;
    return next as List<Station>;
  }
}

/// Stands in for the SDK map: lists stations as tappable texts.
Widget fakeMap({
  required List<Station> stations,
  required ValueChanged<Station> onStationTap,
  required LatLon? myLocation,
  required Future<LatLon?> Function() onLocate,
  required StationsMapController controller,
  Key? key,
}) => Column(
  key: key,
  children: [
    for (final s in stations)
      TextButton(onPressed: () => onStationTap(s), child: Text(s.number)),
  ],
);

Future<void> pumpHome(
  WidgetTester tester, {
  required FakeStationsRepository stations,
  required Future<int> Function() balance,
  LatLon? me,
  FakeSessions? sessions,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stationsRepositoryProvider.overrideWithValue(stations),
        stationsSocketProvider.overrideWithValue(null),
        balanceProvider.overrideWith((_) => balance()),
        locationRepositoryProvider.overrideWithValue(FakeLocation(me)),
        sessionsRepositoryProvider.overrideWithValue(
          sessions ?? FakeSessions(),
        ),
      ],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const ClientHomeScreen(mapBuilder: fakeMap),
            ),
            GoRoute(
              path: '/client/session/:id',
              builder: (_, state) =>
                  Text('session ${state.pathParameters['id']}'),
            ),
            GoRoute(
              path: '/client/stations/:id',
              builder: (_, state) =>
                  Text('station ${state.pathParameters['id']}'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home is the mockup: no search field or filter chips', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.add([
        station(),
        station(
          id: 'busy',
          number: 'ZEUS #7',
          connectors: [connector(status: ConnectorStatus.charging)],
        ),
      ]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('CCS2'), findsNothing);
    expect(find.text('ZEUS #24'), findsOneWidget);
    expect(find.text('ZEUS #7'), findsOneWidget, reason: 'all stations shown');
  });

  testWidgets('location → nearest free station card opens its card', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.add([
        station(
          id: 'busy',
          connectors: [connector(status: ConnectorStatus.charging)],
        ),
        station(),
      ]);
    await pumpHome(
      tester,
      stations: repo,
      balance: () async => 0,
      me: (lat: 43.24, lon: 76.9),
    );
    expect(find.text('Ближайшая свободная станция'), findsOneWidget);
    expect(find.text('ZEUS #24 · 1.1 км'), findsOneWidget);
    await tester.tap(find.text('ZEUS #24 · 1.1 км'));
    await tester.pumpAndSettle();
    expect(find.text('station s1'), findsOneWidget);
  });

  group('a session in progress (after a restart too)', () {
    FakeSessions with_(List<ChargingSession> items) =>
        FakeSessions()..pages[null] = (items: items, next: null);

    testWidgets('card instead of the nearest one; tap opens the session', (
      tester,
    ) async {
      await pumpHome(
        tester,
        stations: FakeStationsRepository()..results.add([station()]),
        balance: () async => 0,
        me: (lat: 43.24, lon: 76.9),
        sessions: with_([session(id: 'live')]),
      );
      expect(find.text('Зарядка идёт'), findsOneWidget);
      expect(find.text('ZEUS #24 · Открыть экран зарядки'), findsOneWidget);
      expect(find.text('Ближайшая свободная станция'), findsNothing);
      await tester.tap(find.text('Зарядка идёт'));
      await tester.pumpAndSettle();
      expect(find.text('session live'), findsOneWidget);
    });

    testWidgets('only finished sessions → no card', (tester) async {
      await pumpHome(
        tester,
        stations: FakeStationsRepository()..results.add([station()]),
        balance: () async => 0,
        sessions: with_([
          session(status: SessionStatus.completed, endedAt: DateTime.now()),
        ]),
      );
      expect(find.textContaining('Открыть экран зарядки'), findsNothing);
    });
  });

  testWidgets('no location permission → no nearest card, map works', (
    tester,
  ) async {
    final repo = FakeStationsRepository()..results.add([station()]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    expect(find.text('Ближайшая свободная станция'), findsNothing);
    expect(find.text('ZEUS #24'), findsOneWidget);
  });

  testWidgets('error → retry → map; pin tap opens the station card', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.addAll([
        const NetworkFailure(),
        [station()],
      ]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZEUS #24'));
    await tester.pumpAndSettle();
    expect(find.text('station s1'), findsOneWidget);
  });

  testWidgets('balance in tenge over the map', (tester) async {
    final repo = FakeStationsRepository()..results.add([station()]);
    await pumpHome(tester, stations: repo, balance: () async => 12443400);
    expect(find.text('124 434 ₸'), findsOneWidget);
    expect(find.text('Пополнить'), findsOneWidget);
  });

  testWidgets('wallet error hides the balance, the map stays', (
    tester,
  ) async {
    final repo = FakeStationsRepository()..results.add([station()]);
    await pumpHome(
      tester,
      stations: repo,
      balance: () async => throw const NetworkFailure(),
    );
    expect(find.byType(ZeusBalancePill), findsNothing);
    expect(find.text('ZEUS #24'), findsOneWidget);
    expect(find.text('Сканировать QR'), findsOneWidget);
  });

  testWidgets('«Пополнить» and profile open their screens; profile logs out', (
    tester,
  ) async {
    final auth = FakeAuthRepository();
    await pumpZeusApp(tester, repo: auth, initialRole: Role.client);

    await tester.tap(find.text('Пополнить'));
    await tester.pumpAndSettle();
    expect(find.text('Пополнить баланс'), findsOneWidget);
    Navigator.of(tester.element(find.text('Пополнить баланс'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ZeusRoundButton));
    await tester.pumpAndSettle();
    expect(find.text('+7 700 123 45 67'), findsOneWidget);
    // Below the screen in the lazy profile list.
    await tester.scrollUntilVisible(
      find.text('Настройки'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(auth.calls, isNot(contains('logout')), reason: 'asked first');

    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    await tester.tap(find.widgetWithText(ZeusButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('logout'));
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/client_home_screen.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/stations_map.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stationsRepositoryProvider.overrideWithValue(stations),
        stationsSocketProvider.overrideWithValue(null),
        balanceProvider.overrideWith((_) => balance()),
        locationRepositoryProvider.overrideWithValue(FakeLocation(me)),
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
  testWidgets('search «манаса» lists the station; a tap opens it', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.add([
        station(),
        station(
          id: 's2',
          number: 'ZEUS #7',
          name: 'Абая',
          address: 'пр. Абая, 1',
        ),
      ]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    await tester.enterText(find.byType(TextField), 'манаса');
    await tester.pumpAndSettle();
    expect(find.text('Манаса · пр. Манаса, 101'), findsOneWidget);
    expect(find.text('Абая · пр. Абая, 1'), findsNothing);
    expect(find.text('CCS2'), findsNothing, reason: 'results replace chips');

    await tester.tap(find.text('Манаса · пр. Манаса, 101'));
    await tester.pumpAndSettle();
    expect(find.text('station s1'), findsOneWidget);
  });

  testWidgets('no match → «Ничего не найдено»', (tester) async {
    final repo = FakeStationsRepository()..results.add([station()]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Ничего не найдено'), findsOneWidget);
  });

  testWidgets('CCS2 + «Быстрая» hide a station without a free fast DC CCS2', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.add([
        station(),
        station(
          id: 's2',
          number: 'ZEUS #7',
          connectors: [connector(powerKw: 40)],
        ),
      ]);
    await pumpHome(tester, stations: repo, balance: () async => 0);
    expect(find.text('ZEUS #7'), findsOneWidget);
    await tester.tap(find.text('CCS2'));
    await tester.tap(find.text('Быстрая'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #24'), findsOneWidget);
    expect(find.text('ZEUS #7'), findsNothing);

    await tester.tap(find.text('Быстрая'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #7'), findsOneWidget);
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
    expect(find.text('Coming soon...'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ZeusRoundButton));
    await tester.pumpAndSettle();
    expect(find.text('+7 700 123 45 67'), findsOneWidget);
    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('logout'));
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}

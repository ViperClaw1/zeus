import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/client_home_screen.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../features/stations/fixtures.dart';
import '../helpers.dart';

class FakeStationsRepository implements StationsRepository {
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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stationsRepositoryProvider.overrideWithValue(stations),
        balanceProvider.overrideWith((_) => balance()),
      ],
      child: const MaterialApp(
        locale: Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ClientHomeScreen(mapBuilder: fakeMap),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('error → retry → map; pin tap opens the station sheet', (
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
    expect(find.text('Свободно 1 из 2 · до 60 кВт'), findsOneWidget);
    expect(find.text('Открыть в 2ГИС'), findsOneWidget);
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
    expect(find.text('Профиль появится здесь'), findsOneWidget);
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('logout'));
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });
}

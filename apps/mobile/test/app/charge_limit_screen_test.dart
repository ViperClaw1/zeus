import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/charge_limit_screen.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import '../features/charging/fakes.dart';
import '../features/stations/fixtures.dart';

const nb = ' ';

Future<FakeSessions> pumpLimit(
  WidgetTester tester, {
  int balance = 500000,
  List<Object> results = const ['sess-1'],
}) async {
  final repo = FakeSessions([...results]);
  final details = StationDetails(
    station: station(),
    photos: const [],
    pricePerKwh: 1950,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        stationDetailsProvider('s1').overrideWithValue(AsyncData(details)),
        balanceProvider.overrideWith((_) => balance),
        sessionsRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/card',
          routes: [
            GoRoute(
              path: '/card',
              builder: (_, _) => const Scaffold(body: Text('card')),
              routes: [
                GoRoute(
                  path: 'charge',
                  builder: (_, _) => const ChargeLimitScreen(
                    stationId: 's1',
                    connectorId: 'c1',
                  ),
                ),
              ],
            ),
            GoRoute(
              path: '/client/stations/:id',
              // A Scaffold, as the real card: the snack bar outlives the move.
              builder: (_, s) =>
                  Scaffold(body: Text('station ${s.pathParameters['id']}')),
            ),
            GoRoute(
              path: '/client/session/:id',
              builder: (_, s) => Text('session ${s.pathParameters['id']}'),
            ),
            GoRoute(
              path: '/client/topup',
              builder: (_, _) => const Text('topup'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(
    GoRouter.of(tester.element(find.text('card'))).push('/card/charge'),
  );
  await tester.pumpAndSettle();
  return repo;
}

Finder button(String label) => find.widgetWithText(FilledButton, label);

bool enabled(WidgetTester tester, Finder b) =>
    tester.widget<FilledButton>(b).onPressed != null;

void main() {
  testWidgets('presets, the kWh switch and the tariff hint', (tester) async {
    await pumpLimit(tester);
    expect(find.text('Порт #1 · CCS2 · 60 кВт'), findsOneWidget);
    expect(find.text('1${nb}000$nb₸'), findsNWidgets(2)); // value + preset
    expect(find.text('≈ 51 кВт·ч по 19,50$nb₸ за 1 кВт·ч'), findsOneWidget);
    expect(find.text('Баланс: 5${nb}000$nb₸'), findsOneWidget);

    await tester.tap(find.text('кВт·ч'));
    await tester.pumpAndSettle();
    expect(find.text('10 кВт·ч'), findsNWidgets(2));
    expect(find.text('≈ 195$nb₸ по 19,50$nb₸ за 1 кВт·ч'), findsOneWidget);
  });

  testWidgets('below 100 ₸ blocks the start', (tester) async {
    await pumpLimit(tester);
    await tester.enterText(find.byType(TextField), '50');
    await tester.pumpAndSettle();
    expect(find.text('Минимум 100 ₸'), findsOneWidget);
    expect(enabled(tester, button('Начать зарядку')), isFalse);
  });

  testWidgets('balance below 100 ₸ offers a top-up', (tester) async {
    await pumpLimit(tester, balance: 5000);
    expect(find.textContaining('меньше 100'), findsOneWidget);
    await tester.tap(button('Пополнить баланс'));
    await tester.pumpAndSettle();
    expect(find.text('topup'), findsOneWidget);
  });

  testWidgets('start opens the session with the limit sent', (tester) async {
    final repo = await pumpLimit(tester);
    await tester.tap(find.text('2${nb}000$nb₸'));
    await tester.pumpAndSettle();
    await tester.tap(button('Начать зарядку'));
    await tester.pumpAndSettle();
    expect(find.text('session sess-1'), findsOneWidget);
    expect(repo.keys, hasLength(1));
  });

  testWidgets('402 → dialog with «Пополнить»', (tester) async {
    await pumpLimit(tester, results: [const InsufficientFundsFailure()]);
    await tester.tap(button('Начать зарядку'));
    await tester.pumpAndSettle();
    expect(find.text('Недостаточно средств'), findsOneWidget);
    await tester.tap(find.text('Пополнить'));
    await tester.pumpAndSettle();
    expect(find.text('topup'), findsOneWidget);
  });

  testWidgets('409 → message and the station card (also after a QR)', (
    tester,
  ) async {
    await pumpLimit(tester, results: [const ConnectorBusyFailure()]);
    await tester.tap(button('Начать зарядку'));
    await tester.pumpAndSettle();
    expect(find.text('station s1'), findsOneWidget);
    expect(find.text('Разъём уже занят. Выберите другой.'), findsOneWidget);
  });
}

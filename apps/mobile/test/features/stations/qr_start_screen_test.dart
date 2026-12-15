import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/qr_start_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import 'fixtures.dart';

/// Home → (scanner replaced by) the QR start; it goes on, replacing itself.
Future<void> pumpStart(
  WidgetTester tester,
  AsyncValue<StationDetails> details, {
  int? c,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [stationDetailsProvider('s1').overrideWithValue(details)],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('home')),
            GoRoute(
              path: '/qr',
              builder: (_, _) => QrStartScreen(stationId: 's1', connector: c),
            ),
            GoRoute(
              path: '/client/charge',
              builder: (_, s) => Text('charge ${s.uri.query}'),
            ),
            GoRoute(
              path: '/client/stations/:id',
              builder: (_, s) => Text('card ${s.uri}'),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  unawaited(GoRouter.of(tester.element(find.text('home'))).push('/qr'));
  await tester.pumpAndSettle();
}

AsyncData<StationDetails> of(Station s) => AsyncData(
  StationDetails(station: s, photos: const [], pricePerKwh: 1950),
);

void main() {
  testWidgets('one free connector → straight to the limit screen', (
    tester,
  ) async {
    await pumpStart(tester, of(station()));
    expect(find.text('charge station=s1&connector=c1'), findsOneWidget);

    GoRouter.of(tester.element(find.textContaining('charge'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget, reason: 'replaced, not stacked');
  });

  testWidgets('connector from the QR busy → the card with it', (tester) async {
    await pumpStart(tester, of(station()), c: 2);
    expect(find.text('card /client/stations/s1?c=2'), findsOneWidget);
  });

  testWidgets('404 → «Станция не найдена» without retry', (tester) async {
    await pumpStart(
      tester,
      const AsyncError(NotFoundFailure(), StackTrace.empty),
    );
    expect(find.text('Станция не найдена'), findsOneWidget);
    expect(find.text('Повторить'), findsNothing);
  });
}

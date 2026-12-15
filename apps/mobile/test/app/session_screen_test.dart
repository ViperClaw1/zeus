import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/app/session_screen.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import '../features/charging/fakes.dart';
import '../features/stations/fixtures.dart';

const nb = ' ';

class _Stations extends StationsController {
  @override
  Future<List<Station>> build() async => [station()];
}

/// Wallet reads, to check the balance follows the session.
int balanceReads = 0;

/// The server side of the session sockets the screen opened.
List<FakeChannel> channels = [];

Future<FakeSessions> pumpSession(
  WidgetTester tester,
  ChargingSession s, {
  List<ChargingSession>? then,
}) async {
  balanceReads = 0;
  channels = [];
  final repo = FakeSessions(const [], [s, ...?then]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionsRepositoryProvider.overrideWithValue(repo),
        sessionSocketProvider.overrideWith((ref, id) {
          final socket = RealtimeSocket(
            url: Uri.parse('ws://test/v1/ws/sessions/$id'),
            token: ({rejected}) async => 't',
            connect: (_) {
              final c = FakeChannel();
              channels.add(c);
              return c;
            },
            backoff: (_) => const Duration(hours: 1),
          );
          ref.onDispose(socket.dispose);
          return socket;
        }),
        stationsProvider.overrideWith(_Stations.new),
        balanceProvider.overrideWith((_) {
          balanceReads++;
          return 12443400;
        }),
      ],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/client/session/sess-1',
          routes: [
            GoRoute(
              path: '/client',
              builder: (_, _) => const Text('home'),
              routes: [
                GoRoute(
                  path: 'session/:id',
                  builder: (_, st) =>
                      SessionScreen(id: st.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return repo;
}

/// Unmounts the screen: its poll and clock timers must not outlive the test.
Future<void> unmount(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox());

Finder button(String label) => find.widgetWithText(FilledButton, label);

void main() {
  testWidgets('charging: heading, port, clock, telemetry, limit gauge', (
    tester,
  ) async {
    await pumpSession(tester, session());
    expect(find.text('Зарядка идёт'), findsOneWidget);
    expect(find.textContaining('ZEUS #24 • Порт #1 • 00:18:'), findsOneWidget);
    expect(find.text('124${nb}434$nb₸'), findsOneWidget);
    expect(find.text('94 кВт'), findsOneWidget);
    expect(find.text('2.2 кВт·ч'), findsOneWidget);
    expect(find.text('18 мин'), findsOneWidget);
    expect(find.text('266$nb₸'), findsOneWidget);
    expect(find.text('26%'), findsOneWidget);
    expect(find.text('Лимит'), findsOneWidget);
    expect(button('Завершить сессию'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('SoC from the station → «Батарея»', (tester) async {
    await pumpSession(tester, session(soc: 68));
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Батарея'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('before the start: «Подключаемся…», «Отменить» stops', (
    tester,
  ) async {
    final repo = await pumpSession(
      tester,
      session(status: SessionStatus.authorized),
    );
    expect(find.text('Подключаемся к станции…'), findsOneWidget);
    await tester.tap(button('Отменить'));
    await tester.pump();
    expect(repo.stops, 1);
    await unmount(tester);
  });

  testWidgets('a failed stop shows the error', (tester) async {
    final repo = await pumpSession(tester, session());
    repo.stopFailure = const NetworkFailure();
    await tester.tap(button('Завершить сессию'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('station_reset: why, and «На главную»', (tester) async {
    await pumpSession(
      tester,
      session(
        status: SessionStatus.failed,
        failure: 'station_reset',
        endedAt: DateTime.now(),
      ),
    );
    expect(
      find.text('Станция перезагрузилась, зарядка остановлена'),
      findsOneWidget,
    );
    await tester.tap(button('На главную'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('no start: «Станция не начала зарядку»', (tester) async {
    await pumpSession(
      tester,
      session(status: SessionStatus.failed, failure: 'start_timeout'),
    );
    expect(find.text('Станция не начала зарядку'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the balance is read again when the status changes', (
    tester,
  ) async {
    await pumpSession(
      tester,
      session(),
      then: [
        session(status: SessionStatus.completed, endedAt: DateTime.now()),
      ],
    );
    final before = balanceReads;
    // (Re)connect → the REST snapshot is read again.
    channels.single.send({'type': 'ready'});
    await tester.pump();
    await tester.pump();
    expect(balanceReads, greaterThan(before));
    final settled = balanceReads;
    await tester.tap(button('На главную'));
    await tester.pumpAndSettle();
    expect(balanceReads, greaterThan(settled));
    await unmount(tester);
  });
}

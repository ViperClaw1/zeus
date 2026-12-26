import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/app/session_screen.dart';
import 'package:zeus_mobile/app/widgets/energy_pulse.dart';
import 'package:zeus_mobile/app/widgets/receipt.dart';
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
  int balance = 100000,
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
          return balance;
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
  testWidgets('charging: heading, port, clock, telemetry, spent gauge', (
    tester,
  ) async {
    await pumpSession(tester, session());
    expect(find.text('Зарядка идёт'), findsOneWidget);
    expect(find.textContaining('ZEUS #24 • Порт #1 • 00:18:'), findsOneWidget);
    expect(find.text('733$nb₸'), findsOneWidget);
    expect(find.text('94 кВт'), findsOneWidget);
    expect(find.text('2.2 кВт·ч'), findsOneWidget);
    expect(find.text('18 мин'), findsOneWidget);
    expect(find.text('266$nb₸'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget, reason: 'the gauge counts up');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('26%'), findsOneWidget);
    expect(find.text('Потрачено'), findsOneWidget);
    expect(button('Завершить сессию'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('SoC from the station → «Батарея»', (tester) async {
    await pumpSession(tester, session(soc: 68));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Батарея'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('no reading yet → «—», not 0%', (tester) async {
    await pumpSession(tester, session(energyWh: 0, powerW: 0, cost: 0));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Ждём данные'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
    await unmount(tester);
  });

  test('pulse path: floor → plug, clamped', () {
    expect(EnergyPulse.at(0), EnergyPulse.path.first);
    expect(EnergyPulse.at(1), EnergyPulse.path.last);
    expect(EnergyPulse.at(2), EnergyPulse.path.last);
    expect(EnergyPulse.at(0.5), EnergyPulse.path[2]);
  });

  testWidgets('energy pulse runs only while charging', (tester) async {
    await pumpSession(tester, session());
    expect(find.byType(EnergyPulse), findsOneWidget);
    await unmount(tester);
    await pumpSession(tester, session(status: SessionStatus.stopping));
    expect(find.byType(EnergyPulse), findsNothing);
    await unmount(tester);
  });

  testWidgets('reduce motion: no pulse, the gauge shows the value at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpSession(tester, session());
    await tester.pump();
    expect(find.text('26%'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EnergyPulse),
        matching: find.byType(Stack),
      ),
      findsNothing,
    );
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

  testWidgets('station_reset: why, a new start, and «На главную»', (
    tester,
  ) async {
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
    expect(button('Начать зарядку'), findsOneWidget);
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
    expect(button('Начать зарядку'), findsNothing);
    await unmount(tester);
  });

  testWidgets('stopped on a low balance → «Пополнить», live over WS', (
    tester,
  ) async {
    await pumpSession(tester, session());
    expect(find.textContaining('около 100 ₸'), findsNothing);
    channels.single.send({
      'type': 'session.update',
      'session': {
        'id': 'sess-1',
        'status': 'stopping',
        'stopReason': 'low_balance',
        'stationId': 's1',
        'connectorId': 'c1',
        'startedAt': DateTime.now().toUtc().toIso8601String(),
        'energyWh': 7000,
        'cost': 90000,
      },
    });
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('около 100 ₸'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Пополнить'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'fits the screen');
    await unmount(tester);
  });

  group('completed: the summary (217:5324)', () {
    final start = DateTime(2026, 11, 20, 14, 32);
    ChargingSession done({String? stop, String? receipt}) => session(
      status: SessionStatus.completed,
      startedAt: start,
      endedAt: start.add(const Duration(minutes: 24)),
      energyWh: 34200,
      cost: 143400,
      stopReason: stop,
      receiptUrl: receipt,
    );

    testWidgets('receipt card: station, time, energy, total', (tester) async {
      await pumpSession(tester, done());
      expect(find.text('Зарядка завершена'), findsOneWidget);
      expect(find.text('Хорошей дороги. До новой энергии!'), findsOneWidget);
      expect(find.text('ZEUS #24 · пр. Манаса, 101'), findsOneWidget);
      expect(find.text('20 ноября · 14:32–14:56 · CCS2'), findsOneWidget);
      expect(find.text('34.2 кВт·ч'), findsOneWidget);
      expect(find.text('24 мин'), findsOneWidget);
      expect(find.text('Кошелёк'), findsOneWidget);
      expect(find.text('1${nb}434$nb₸'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'fits the screen');
      await unmount(tester);
    });

    testWidgets('no receipt yet → «Чек формируется», disabled', (
      tester,
    ) async {
      await pumpSession(tester, done());
      final pending = tester.widget<FilledButton>(button('Чек формируется'));
      expect(pending.onPressed, isNull);
      await unmount(tester);
    });

    testWidgets('the receipt issued later enables the button by itself', (
      tester,
    ) async {
      await pumpSession(
        tester,
        done(),
        then: [
          done(),
          done(receipt: 'https://zeus.kz/r/1.pdf'),
        ],
      );
      await tester.pump(receiptPollInterval);
      await tester.pump();
      expect(button('Чек формируется'), findsOneWidget);
      await tester.pump(receiptPollInterval);
      await tester.pump();
      final pdf = tester.widget<FilledButton>(button('Скачать чек PDF'));
      expect(pdf.onPressed, isNotNull);
      await unmount(tester);
    });

    testWidgets('no receipt in 3 min → look in the history, polling stops', (
      tester,
    ) async {
      await pumpSession(tester, done());
      for (var i = 0; i < receiptPolls; i++) {
        await tester.pump(receiptPollInterval);
      }
      expect(button('Чек формируется'), findsOneWidget);
      await tester.pump(receiptPollInterval);
      final late = tester.widget<FilledButton>(
        button('Чек появится в истории зарядок'),
      );
      expect(late.onPressed, isNull);
      expect(tester.takeException(), isNull, reason: 'fits the button');
      // No unmount: a timer still running would fail the test.
    });

    testWidgets('a free session has no receipt button', (tester) async {
      await pumpSession(
        tester,
        session(
          status: SessionStatus.completed,
          startedAt: start,
          endedAt: start.add(const Duration(minutes: 1)),
          cost: 0,
        ),
      );
      expect(find.text('Зарядка завершена'), findsOneWidget);
      expect(find.textContaining('Чек'), findsNothing);
      await unmount(tester);
    });

    testWidgets('interrupted but paid: the receipt fits a small phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640) * 3;
      addTearDown(tester.view.reset);
      await pumpSession(
        tester,
        session(
          status: SessionStatus.failed,
          failure: 'station_reset',
          startedAt: start,
          endedAt: start.add(const Duration(minutes: 24)),
          receiptUrl: 'https://zeus.kz/r/1.pdf',
        ),
      );
      final pdf = tester.widget<FilledButton>(button('Скачать чек PDF'));
      expect(pdf.onPressed, isNotNull);
      expect(button('Начать зарядку'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'fits the screen');
      await unmount(tester);
    });

    testWidgets('receipt issued → «Скачать чек PDF»', (tester) async {
      await pumpSession(tester, done(receipt: 'https://zeus.kz/r/1.pdf'));
      final pdf = tester.widget<FilledButton>(button('Скачать чек PDF'));
      expect(pdf.onPressed, isNotNull);
      expect(button('Начать зарядку'), findsNothing);
      await unmount(tester);
    });

    testWidgets('low balance: «Пополнить» and «Начать зарядку»', (
      tester,
    ) async {
      await pumpSession(tester, done(stop: 'low_balance'));
      expect(find.textContaining('около 100 ₸'), findsOneWidget);
      expect(button('Начать зарядку'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'fits the screen');
      await unmount(tester);
    });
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

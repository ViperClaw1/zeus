import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/app/widgets/card_back_button.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';
import 'fakes.dart';

void main() {
  late FakePartner partner;
  setUp(() => partner = FakePartner());

  Future<GoRouter> open(WidgetTester tester, [String? path]) async {
    tester.view
      ..physicalSize = const Size(390, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = await pumpZeusApp(
      tester,
      repo: FakeAuthRepository(),
      initialRole: Role.partner,
      partner: partner,
    );
    final router = container.read(routerProvider);
    if (path != null) {
      unawaited(router.push(path));
      await tester.pumpAndSettle();
    }
    return router;
  }

  // Bottom edge of the menu above the screen edge, with a 48 px system inset.
  for (final (name, platform, side, gap) in [
    ('three buttons', TargetPlatform.android, 0.0, 48.0 + 16),
    ('gestures', TargetPlatform.android, 24.0, 48.0),
    ('iOS', TargetPlatform.iOS, 0.0, 48.0),
  ]) {
    testWidgets(
      'menu above the system bar: $name',
      (tester) async {
        tester.view
          ..padding = const FakeViewPadding(bottom: 48)
          ..viewPadding = const FakeViewPadding(bottom: 48)
          ..systemGestureInsets = FakeViewPadding(left: side, bottom: 48);
        await open(tester);
        final menu = find
            .ancestor(
              of: find.text('Финансы'),
              matching: find.byType(Container),
            )
            .last;
        expect(2400 - tester.getRect(menu).bottom, gap);
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  group('home', () {
    testWidgets('closed month, debt, income of the chosen period', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('Добрый день, Данияр'), findsOneWidget);
      expect(find.textContaining('ТОО «Энерджи Плюс»'), findsOneWidget);
      expect(find.textContaining('ноябрь'), findsOneWidget);
      expect(find.textContaining(nb('200 000 ₸')), findsOneWidget);
      expect(find.textContaining(nb('45 700 ₸')), findsOneWidget);
      expect(find.text(nb('10 000 ₸')), findsOneWidget);

      await tester.tap(find.text('Месяц'));
      await tester.pumpAndSettle();
      expect(find.text(nb('30 000 ₸')), findsOneWidget);
    });

    testWidgets('a lost station is on top; tap opens it', (tester) async {
      await open(tester);
      await tester.tap(find.text('ZEUS #21 не на связи'));
      await tester.pumpAndSettle();
      expect(partner.calls, contains('station 21'));
      expect(find.text('Написать в поддержку'), findsOneWidget);
      expect(find.text('Перезагрузить станцию'), findsNothing);
    });

    testWidgets('a failed part says so, the rest works; retry', (
      tester,
    ) async {
      partner.failures['dashboard'] = const NetworkFailure();
      await open(tester);
      expect(find.byType(ErrorView), findsNWidgets(2));
      expect(find.text('Мои станции'), findsOneWidget);
      partner.failures.clear();
      await tester.tap(find.text('Повторить').first);
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsNothing);
    });
  });

  testWidgets('stations: tiles filter, search by number', (tester) async {
    await open(tester);
    await tester.tap(find.text('Станции'));
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #24'), findsOneWidget);
    await tester.tap(find.text('Офлайн').first);
    await tester.pumpAndSettle();
    expect(find.text('ZEUS #24'), findsNothing);
    expect(find.text('ZEUS #21'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '24');
    await tester.pumpAndSettle();
    expect(find.text('Ничего не нашлось'), findsOneWidget);
  });

  testWidgets('opened by a push: «Назад» leads home', (tester) async {
    final router = await open(tester);
    for (final (path, back) in [
      ('/partner/stations/24', find.byType(CardBackButton)),
      ('/partner/support', find.byTooltip('Назад')),
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Добрый день, Данияр'), findsOneWidget);
    }
  });

  testWidgets('a row wraps only when both parts do not fit', (tester) async {
    Future<double> valueTop(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(width: width, child: const InfoRow('Label', '1')),
          ),
        ),
      );
      return tester.getTopLeft(find.text('1')).dy -
          tester.getTopLeft(find.text('Label:')).dy;
    }

    // The label is wider than half of the row, yet there is room for both.
    await valueTop(400);
    final label = tester.getSize(find.text('Label:')).width;
    final value = tester.getSize(find.text('1')).width;
    expect(await valueTop(label + value + 12), 0);
    expect(tester.getSize(find.text('Label:')).height, 20);
    expect(await valueTop(label + value), greaterThan(0));
  });

  testWidgets('station: today, connectors, latest charges', (tester) async {
    await open(tester, '/partner/stations/24');
    expect(find.text('Абая 24 · 120 кВт'), findsOneWidget);
    expect(find.text(nb('7 200 ₸')), findsOneWidget);
    expect(find.text('30 кВт·ч · 40 мин'), findsOneWidget);
    expect(find.text('1 · CCS2 · 120 кВт'), findsOneWidget);
    expect(find.textContaining('14:20 — 14:58'), findsOneWidget);
    expect(find.text(nb('32 кВт·ч · 3 840 ₸')), findsOneWidget);
  });

  testWidgets('foreign or deleted station → an error, not a crash', (
    tester,
  ) async {
    partner.failures['station'] = const NotFoundFailure();
    await open(tester, '/partner/stations/99');
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('Перезагрузить станцию'), findsNothing);
  });

  group('reset', () {
    Future<void> tapText(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('only after the second «yes», then the answer', (
      tester,
    ) async {
      await open(tester, '/partner/stations/24');
      await tapText(tester, 'Перезагрузить станцию');
      expect(find.text('Перезагрузить ZEUS #24?'), findsOneWidget);
      expect(find.textContaining('Сейчас идёт 1 зарядка'), findsOneWidget);

      await tapText(tester, 'Да, перезагрузить');
      expect(partner.calls, isNot(contains('reset 24')));
      expect(find.textContaining('Зарядка 1 клиента прервётся'), findsOne);

      partner.resetGate = Completer();
      await tester.tap(find.text('Перезагрузить сейчас'));
      await tester.pump();
      expect(partner.calls, contains('reset 24'));
      expect(find.text('Отправляем команду…'), findsOneWidget);
      // The command is on its way: the sheet stays until the answer.
      await tester.tapAt(const Offset(10, 10));
      await tester.fling(
        find.text('Отправляем команду…'),
        const Offset(0, 600),
        2000,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Отправляем команду…'), findsOneWidget);

      partner.resetGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Станция перезагружается'), findsOneWidget);
      await tapText(tester, 'Вернуться к станции');
      expect(find.text('Станция перезагружается'), findsNothing);
      expect(partner.calls.where((c) => c == 'reset 24'), hasLength(1));
    });

    testWidgets('a double tap on the first «yes» does not confirm both', (
      tester,
    ) async {
      await open(tester, '/partner/stations/24');
      await tapText(tester, 'Перезагрузить станцию');
      final at = tester.getCenter(find.text('Да, перезагрузить'));
      await tester.tapAt(at);
      await tester.pump();
      await tester.tapAt(at);
      await tester.pumpAndSettle();
      expect(partner.calls, isNot(contains('reset 24')));
    });

    for (final (name, prepare, text) in [
      (
        'rejected',
        (FakePartner p) => p.resetResult = ResetResult.rejected,
        'Станция отказалась',
      ),
      (
        'no answer',
        (FakePartner p) => p.resetResult = ResetResult.failed,
        'Станция не ответила',
      ),
      (
        'offline',
        (FakePartner p) => p.failures['reset'] = const StationOfflineFailure(),
        'едоступна',
      ),
    ]) {
      testWidgets('$name → says that nothing happened', (tester) async {
        prepare(partner);
        await open(tester, '/partner/stations/24');
        await tapText(tester, 'Перезагрузить станцию');
        await tapText(tester, 'Да, перезагрузить');
        await tapText(tester, 'Перезагрузить сейчас');
        expect(find.text('Не удалось перезагрузить'), findsOneWidget);
        expect(find.textContaining(text), findsOneWidget);
      });
    }
  });

  testWidgets('charges by day, the next page at the end', (tester) async {
    PartnerSession at(String id, int day, {bool active = false}) =>
        PartnerSession(
          id: id,
          connectorId: '24-1',
          startedAt: DateTime.utc(2026, 11, day, 10),
          active: active,
        );
    partner.pages = {
      null: (items: [at('a', 20, active: true), at('b', 20)], next: 'c2'),
      'c2': (items: [at('c', 19)], next: null),
    };
    await open(tester, '/partner/stations/24/sessions');
    expect(partner.calls, contains('sessions c2'));
    expect(find.text('20 ноября'), findsOneWidget);
    expect(find.text('19 ноября'), findsOneWidget);
    expect(find.text('10:00 · идёт'), findsOneWidget);
    expect(find.text('10:00 · без зарядки'), findsNWidgets(2));
  });

  testWidgets('statistics: connectors, load; the period switches', (
    tester,
  ) async {
    await open(tester, '/partner/stations/24/stats');
    // The current period is not over: no comparison with a full one.
    expect(find.textContaining('к вчера'), findsNothing);
    expect(find.text('1 · CCS2 · 2 сессии:'), findsOneWidget);
    expect(find.text('2 · CCS2 · 0 сессий:'), findsOneWidget);
    expect(find.text('14:00 · 50 кВт·ч'), findsOneWidget);
    expect(find.text('00:00 — 09:00'), findsOneWidget);

    await tester.tap(find.text('Год'));
    await tester.pumpAndSettle();
    expect(partner.calls, contains('stats 24 year'));
    expect(find.text('Самое тихое время:'), findsNothing);
  });
}

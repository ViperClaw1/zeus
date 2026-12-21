import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/widgets/start_charge_button.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import '../features/charging/fakes.dart';

Future<FakeSessions> pumpButton(
  WidgetTester tester, {
  String? connector = 'c1',
  List<Object> results = const ['sess-1'],
}) async {
  final repo = FakeSessions([...results]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionsRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: '/client/card',
          routes: [
            GoRoute(
              path: '/client',
              builder: (_, _) => const Text('home'),
              routes: [
                GoRoute(
                  path: 'card',
                  builder: (_, _) =>
                      Scaffold(body: StartChargeButton(connectorId: connector)),
                ),
                GoRoute(
                  path: 'session/:id',
                  builder: (_, s) => Text('session ${s.pathParameters['id']}'),
                ),
                GoRoute(path: 'topup', builder: (_, _) => const Text('topup')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Finder get start => find.widgetWithText(FilledButton, 'Начать зарядку');

Future<void> tapStart(WidgetTester tester) async {
  await tester.tap(start);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'one tap starts; back skips the card',
    (
      tester,
    ) async {
      await pumpButton(tester);
      await tapStart(tester);
      expect(find.text('session sess-1'), findsOneWidget);

      GoRouter.of(tester.element(find.text('session sess-1'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    },
  );

  testWidgets('no connector picked → disabled, asks to pick one', (
    tester,
  ) async {
    await pumpButton(tester, connector: null);
    final pick = find.widgetWithText(FilledButton, 'Выберите коннектор');
    expect(tester.widget<FilledButton>(pick).onPressed, isNull);
    expect(start, findsNothing);
  });

  testWidgets(
    '402 → dialog with «Пополнить»',
    (
      tester,
    ) async {
      await pumpButton(tester, results: [const InsufficientFundsFailure()]);
      await tapStart(tester);
      expect(find.text('Недостаточно средств'), findsOneWidget);
      await tester.tap(find.text('Пополнить'));
      await tester.pumpAndSettle();
      expect(find.text('topup'), findsOneWidget);
    },
  );

  testWidgets('409 → message, the card stays', (tester) async {
    await pumpButton(tester, results: [const ConnectorBusyFailure()]);
    await tapStart(tester);
    expect(find.text('Разъём уже занят. Выберите другой.'), findsOneWidget);
    expect(start, findsOneWidget);
  });

  testWidgets('already charging → says where the session is', (tester) async {
    await pumpButton(tester, results: [const SessionActiveFailure()]);
    await tapStart(tester);
    expect(
      find.text('У вас уже идёт зарядка. Откройте её на главной.'),
      findsOneWidget,
    );
  });
}

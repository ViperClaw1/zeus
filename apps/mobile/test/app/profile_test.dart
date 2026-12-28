import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/profile/history_controller.dart';
import 'package:zeus_mobile/features/support/presentation/support_chat_screen.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../features/charging/fakes.dart';
import '../helpers.dart';

const nb = '\u00A0';

void main() {
  late FakeAuthRepository auth;
  setUp(() => auth = FakeAuthRepository());

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byType(ZeusRoundButton));
    await tester.pumpAndSettle();
  }

  // The profile list is lazy: items below the screen are not built yet.
  Future<void> reveal(WidgetTester tester, String item) async {
    await tester.scrollUntilVisible(
      find.text(item),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String item) async {
    await reveal(tester, item);
    await tester.tap(find.text(item));
    await tester.pumpAndSettle();
  }

  testWidgets('profile: phone from GET /me (+996 too), balance, menu', (
    tester,
  ) async {
    await pumpZeusApp(
      tester,
      repo: auth,
      initialRole: Role.client,
      profile: FakeProfile()..number = '+996700123456',
      balance: 2145000,
    );
    await openProfile(tester);
    expect(find.text('+996 700 123 456'), findsOneWidget);
    expect(find.text('21 450 ₸'), findsOneWidget);
    expect(find.text('МОЙ АВТОМОБИЛЬ'), findsOneWidget);
    expect(find.text('Kaspi Gold'), findsNothing, reason: 'no saved cards yet');
    await reveal(tester, 'История зарядок');
    expect(find.text('История зарядок'), findsOneWidget);
  });

  testWidgets(
    'history: rows, «Чек» only with a receipt, next page at the end',
    (
      tester,
    ) async {
      final sessions = FakeSessions()
        ..pages[null] = (
          items: [
            for (var i = 0; i < 20; i++)
              session(
                id: 's$i',
                energyWh: 38100,
                cost: 145000,
                receiptUrl: i == 0 ? 'https://receipt.example/1' : null,
                startedAt: DateTime(2026, 11, 4, 21, 6),
              ),
          ],
          next: 'c2',
        )
        ..pages['c2'] = (items: [session(id: 'last')], next: null);
      final container = await pumpZeusApp(
        tester,
        repo: auth,
        initialRole: Role.client,
        sessions: sessions,
      );
      await openProfile(tester);
      await open(tester, 'История зарядок');

      expect(find.text('1 450 ₸'), findsWidgets);
      expect(find.text('4 ноября, 21:06 · 38,1 кВт·ч'), findsWidgets);
      expect(find.text('Станция'), findsWidgets, reason: 'unknown stationId');
      expect(find.text('Чек'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -5000));
        await tester.pumpAndSettle();
      }
      expect(container.read(historyProvider).value!.items, hasLength(21));
    },
  );

  testWidgets('history: no sessions → empty text', (tester) async {
    await pumpZeusApp(tester, repo: auth, initialRole: Role.client);
    await openProfile(tester);
    await open(tester, 'История зарядок');
    expect(find.text('Зарядок пока нет'), findsOneWidget);
  });

  group('wallet', () {
    WalletTransaction op(
      String id,
      WalletTransactionType type,
      int amount, {
      TopupMethod? method,
      String? receipt,
    }) => WalletTransaction(
      id: id,
      type: type,
      amount: amount,
      createdAt: DateTime(2026, 12, 14, 9, 5),
      method: method,
      receiptUrl: receipt,
      sessionId: type == WalletTransactionType.charging ? 'sess-1' : null,
    );

    testWidgets('balance, signed amounts by type, next page at the end', (
      tester,
    ) async {
      final wallet = FakeWallet()
        ..pages[null] = (
          items: [
            op(
              't0',
              WalletTransactionType.topup,
              500000,
              method: TopupMethod.kaspi,
            ),
            op(
              't1',
              WalletTransactionType.charging,
              -26664,
              receipt: 'https://zeus.kz/r/1.pdf',
            ),
            op('t2', WalletTransactionType.refund, 10000),
            op('t3', WalletTransactionType.adjustment, -100),
            for (var i = 4; i < 20; i++)
              op('t$i', WalletTransactionType.topup, 100000),
          ],
          next: 'c2',
        )
        ..pages['c2'] = (
          items: [op('last', WalletTransactionType.topup, 100)],
          next: null,
        );
      final container = await pumpZeusApp(
        tester,
        repo: auth,
        initialRole: Role.client,
        wallet: wallet,
      );
      await openProfile(tester);
      await open(tester, 'Кошелёк');

      expect(find.text('124${nb}434$nb₸'), findsWidgets);
      expect(find.text('Пополнение · Kaspi'), findsOneWidget);
      expect(find.text('+5${nb}000$nb₸'), findsOneWidget);
      expect(find.text('Зарядка'), findsOneWidget);
      expect(find.text('−266$nb₸'), findsOneWidget);
      expect(find.text('Чек'), findsOneWidget, reason: 'only with a receipt');
      expect(find.text('Возврат'), findsOneWidget);
      expect(find.text('Корректировка'), findsOneWidget);
      expect(find.text('14 декабря, 09:05'), findsWidgets);

      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -5000));
        await tester.pumpAndSettle();
      }
      expect(container.read(walletHistoryProvider).value!.items, hasLength(21));
    });

    testWidgets('no operations → empty text', (tester) async {
      await pumpZeusApp(tester, repo: auth, initialRole: Role.client);
      await openProfile(tester);
      await open(tester, 'Кошелёк');
      expect(find.text('Операций пока нет'), findsOneWidget);
    });
  });

  testWidgets('settings: language switches at once and is saved', (
    tester,
  ) async {
    final flags = FakeFlagsStorage()..onboardingSeen = true;
    await pumpZeusApp(
      tester,
      repo: auth,
      initialRole: Role.client,
      flags: flags,
    );
    await openProfile(tester);
    await open(tester, 'Настройки');
    expect(find.text('Русский'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Қазақша').last);
    await tester.pumpAndSettle();
    expect(find.text('Қосымша баптаулары'), findsOneWidget);
    expect(flags.language, 'kk');
  });

  testWidgets('delete account: money on the wallet → stays, support hint', (
    tester,
  ) async {
    final profile = FakeProfile()
      ..deleteFailure = const BalanceNotZeroFailure();
    await pumpZeusApp(
      tester,
      repo: auth,
      initialRole: Role.client,
      profile: profile,
    );
    await openProfile(tester);
    await open(tester, 'Настройки');
    await tester.tap(find.text('Удалить аккаунт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(profile.deletes, 1);
    expect(find.textContaining('обратитесь в поддержку'), findsOneWidget);
    expect(auth.calls, isNot(contains('logout')));
  });

  testWidgets('delete account: confirmed → deleted and signed out', (
    tester,
  ) async {
    final profile = FakeProfile();
    await pumpZeusApp(
      tester,
      repo: auth,
      initialRole: Role.client,
      profile: profile,
    );
    await openProfile(tester);
    await open(tester, 'Настройки');
    await tester.tap(find.text('Удалить аккаунт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(profile.deletes, 0, reason: 'cancel deletes nothing');

    await tester.tap(find.text('Удалить аккаунт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(profile.deletes, 1);
    expect(auth.calls, contains('logout'));
    expect(find.text('Введите номер телефона'), findsOneWidget);
  });

  testWidgets('about → terms of use', (tester) async {
    await pumpZeusApp(tester, repo: auth, initialRole: Role.client);
    await openProfile(tester);
    await open(tester, 'О приложении');
    await tester.tap(find.text('Условия использования'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon...'), findsOneWidget);
  });

  testWidgets('about → privacy policy opens in the browser', (tester) async {
    final urls = <Object?>[];
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      urls.add((call.arguments as Map)['url']);
      return true;
    });
    await pumpZeusApp(tester, repo: auth, initialRole: Role.client);
    await openProfile(tester);
    await open(tester, 'О приложении');
    await tester.tap(find.text('Политика конфиденциальности'));
    await tester.pumpAndSettle();
    expect(urls, contains('https://zeus-energy.kz/privacy-policy'));
  });

  testWidgets('CO₂ placeholder; «Начать чат» opens the chat', (
    tester,
  ) async {
    await pumpZeusApp(tester, repo: auth, initialRole: Role.client);
    await openProfile(tester);
    expect(find.text('96 кг CO₂'), findsOneWidget);
    expect(find.text('Поддержка 24/7'), findsOneWidget);
    await open(tester, 'Начать чат');
    expect(find.byType(SupportChatScreen), findsOneWidget);
  });
}

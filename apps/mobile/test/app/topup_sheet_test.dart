import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/router.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/features/wallet/presentation/topup_sheet.dart';

import '../helpers.dart';

void main() {
  const nb = '\u00A0';
  const card = SavedCard(
    id: 'card-1',
    brand: CardBrand.visa,
    last4: '4408',
    bankName: 'Kaspi Gold',
  );

  Future<FakeWallet> openSheet(
    WidgetTester tester, {
    List<SavedCard> cards = const [],
  }) async {
    final wallet = FakeWallet()..savedCards = cards;
    final c = await pumpZeusApp(
      tester,
      repo: FakeAuthRepository(),
      initialRole: Role.client,
      wallet: wallet,
    );
    unawaited(c.read(routerProvider).push('/client/topup'));
    await tester.pumpAndSettle();
    return wallet;
  }

  Finder addCard() => find.text('Добавить способ оплаты');

  testWidgets('balance, no cards hint; methods disabled until an amount', (
    tester,
  ) async {
    final wallet = await openSheet(tester);
    expect(find.text('Пополнить баланс'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TopupSheet),
        matching: find.text('124${nb}434$nb₸'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Сохранённых карт пока нет'), findsOneWidget);
    await tester.tap(addCard());
    await tester.pumpAndSettle();
    expect(wallet.requests, isEmpty);
  });

  testWidgets('out of range: the range is shown, nothing is paid', (
    tester,
  ) async {
    final wallet = await openSheet(tester);
    await tester.enterText(find.byType(TextField), '99');
    await tester.pumpAndSettle();
    expect(find.text('Сумма от 100$nb₸ до 200${nb}000$nb₸'), findsOneWidget);
    await tester.tap(addCard());
    await tester.pumpAndSettle();
    expect(wallet.requests, isEmpty);
  });

  testWidgets(
    'new card: paid in tiyn, saved, the sheet closes with a snackbar',
    (
      tester,
    ) async {
      final wallet = await openSheet(tester);
      await tester.enterText(find.byType(TextField), '5000');
      await tester.pump();
      await tester.tap(addCard());
      await tester.pumpAndSettle();
      expect(wallet.requests.single.amount, 500000);
      expect(wallet.requests.single.save, isTrue);
      expect(find.byType(TopupSheet), findsNothing);
      expect(find.text('Баланс пополнен на 5${nb}000$nb₸'), findsOneWidget);
    },
  );

  testWidgets('saved card: tap pays with it; declined stays open', (
    tester,
  ) async {
    final wallet = await openSheet(tester, cards: [card]);
    wallet.topups
      ..clear()
      ..add(
        const Topup(
          id: 't1',
          status: TopupStatus.failed,
          amount: 131300,
          failureCode: 'declined',
        ),
      );
    expect(find.text('Kaspi Gold'), findsOneWidget);
    expect(find.text('•••• 4408'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1313');
    await tester.pump();
    await tester.tap(find.text('Kaspi Gold'));
    await tester.pumpAndSettle();
    expect(wallet.requests.single.card, 'card-1');
    expect(find.byType(TopupSheet), findsOneWidget);
    expect(find.textContaining('Банк отклонил платёж'), findsOneWidget);
  });

  testWidgets('no acquirer on the server → its message', (tester) async {
    final wallet = await openSheet(tester);
    wallet.failure = const PaymentsUnavailableFailure();
    await tester.enterText(find.byType(TextField), '5000');
    await tester.pump();
    await tester.tap(addCard());
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Оплата картой временно недоступна'),
      findsOneWidget,
    );
  });
}

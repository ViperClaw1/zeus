import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

/// Spec wallet-payments «Ручной возврат»: from the client's history of charges.
void main() {
  Finder submit() => find.widgetWithText(ZeusAdminButton, 'Вернуть');
  Finder refundButton() => find.byTooltip('Вернуть на баланс');

  Future<FakeUsersRepository> open(
    WidgetTester tester,
    List<UserCharge> history,
  ) async {
    final users = FakeUsersRepository([user()])..history = history;
    await pumpAdmin(tester, signedIn: true, users: users);
    await tester.tap(find.text('Пользователи'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(users.users.first.title));
    await tester.pumpAndSettle();
    return users;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// «Вернуть» in the form, then «Вернуть» in the confirmation over it.
  Future<void> send(WidgetTester tester) async {
    await tap(tester, submit());
    await tap(tester, find.text('Вернуть').last);
  }

  testWidgets('at most what is left, with a reason; the row shows it after', (
    tester,
  ) async {
    final users = await open(tester, [charge('a', cost: 150000)]);
    await tap(tester, refundButton());
    expect(find.text('Возврат на баланс'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('refund-amount')),
        matching: find.text('1500'),
      ),
      findsOneWidget,
    );
    // No reason yet: nothing is sent.
    await tap(tester, submit());
    expect(users.calls.where((c) => c.startsWith('refund')), isEmpty);

    await tester.enterText(find.byKey(const Key('refund-amount')), '1600');
    await tester.pumpAndSettle();
    expect(find.textContaining('Не больше 1\u00A0500'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('refund-amount')), '500,5');
    await tester.enterText(
      find.byKey(const Key('refund-reason')),
      ' Недодала ',
    );
    await tester.pumpAndSettle();
    await send(tester);
    expect(
      users.calls.singleWhere((c) => c.startsWith('refund')),
      startsWith('refund a 50050 "Недодала" '),
    );
    expect(find.text('Возврат на баланс'), findsNothing);
    expect(
      find.text(
        'Вернули ${formatTenge(50050, withTiyn: true)} на баланс клиента',
      ),
      findsOneWidget,
    );
    expect(find.text('вернули ${formatTenge(50050)}'), findsOneWidget);
    // Still 999,50 ₸ left: the button stays.
    expect(refundButton(), findsOneWidget);
  });

  testWidgets('a failure stays in the dialog; the retry is the same refund', (
    tester,
  ) async {
    final users = await open(tester, [charge('a', cost: 150000)]);
    users.refundFailure = const NetworkFailure();
    await tap(tester, refundButton());
    await tester.enterText(find.byKey(const Key('refund-reason')), 'Сбой');
    await tester.pumpAndSettle();
    await send(tester);
    expect(find.text('Нет подключения к интернету'), findsOneWidget);

    users.refundFailure = null;
    await send(tester);
    final sent = users.calls.where((c) => c.startsWith('refund')).toList();
    expect(sent, hasLength(2));
    expect(sent.first.split(' ').last, sent.last.split(' ').last);
    expect(find.text('Возврат на баланс'), findsNothing);
  });

  testWidgets('refused by the server: its reason, the dialog stays', (
    tester,
  ) async {
    final users = await open(tester, [charge('a', cost: 150000)]);
    users.refundFailure = const RefundExceedsCostFailure();
    await tap(tester, refundButton());
    await tester.enterText(find.byKey(const Key('refund-reason')), 'r');
    await tester.pumpAndSettle();
    await send(tester);
    expect(find.textContaining('уже вернули часть'), findsOneWidget);
  });

  testWidgets('no button for a running or a free charge', (
    tester,
  ) async {
    await open(tester, [
      charge('a', state: ChargeState.active, cost: 5300),
      charge('b', cost: 0),
    ]);
    expect(refundButton(), findsNothing);
  });

  testWidgets('a «no» in the confirmation sends nothing, the form stays', (
    tester,
  ) async {
    final users = await open(tester, [charge('a', cost: 150000)]);
    await tap(tester, refundButton());
    await tester.enterText(find.byKey(const Key('refund-reason')), 'r');
    await tester.pumpAndSettle();
    await tap(tester, submit());
    expect(find.text('Вернуть деньги?'), findsOneWidget);
    await tap(tester, find.text('Отмена').last);
    expect(users.calls.where((c) => c.startsWith('refund')), isEmpty);
    expect(find.text('Возврат на баланс'), findsOneWidget);
  });
}

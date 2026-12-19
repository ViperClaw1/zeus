import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/partner_payouts.dart';
import 'package:zeus_api/zeus_api.dart' show ZeusApi;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

import '../../helpers.dart';

void main() {
  /// «ТОО Альфа» is owed 200 000 ₸, its panel is open.
  Future<FakeFinanceRepository> open(
    WidgetTester tester, {
    int owed = 20000000,
    String? account = 'KZ123456789012344417',
  }) async {
    final finance = FakeFinanceRepository()
      ..owed = owed
      ..account = account;
    await pumpAdmin(
      tester,
      signedIn: true,
      role: Role.accountant,
      finance: finance,
    );
    final row = find.textContaining('ТОО Альфа');
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    finance.calls.clear();
    return finance;
  }

  Finder record() => find.widgetWithText(ZeusAdminButton, 'Записать выплату');
  bool enabled(WidgetTester tester) =>
      tester.widget<ZeusAdminButton>(record()).onPressed != null;

  Future<void> fill(WidgetTester tester, String amount) async {
    await tester.enterText(find.byKey(const Key('payout-amount')), amount);
    await tester.enterText(find.byKey(const Key('payout-reference')), ' 118 ');
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(record());
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Записать выплату').last,
    );
    await tester.pumpAndSettle();
  }

  test('the day goes to the API without a time', () async {
    Object? body;
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            body = o.data;
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 201,
                data: {'owed': 0, 'items': <Object>[]},
              ),
            );
          },
        ),
      );
    final repo = FinanceRepository(
      ZeusApi(dio: dio, interceptors: const []).getAdminApi(),
    );
    await repo.recordPayout(
      'p1',
      Payout(amount: 5, reference: '118', paidOn: DateTime(2026, 12, 9)),
    );
    expect(jsonDecode(body! as String), {
      'amount': 5,
      'reference': '118',
      'paidOn': '2026-12-09',
    });
  });

  testWidgets('record: asks first, then the debt goes down', (tester) async {
    final finance = await open(tester);
    expect(find.text('KZ123456789012344417'), findsOneWidget);
    expect(enabled(tester), isFalse);

    await fill(tester, '150 000,50');
    await tester.tap(record());
    await tester.pumpAndSettle();
    expect(find.textContaining('№ 118'), findsOneWidget);
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(finance.calls, isEmpty);

    await confirm(tester);
    final now = almatyTime(DateTime.now());
    final day = DateTime(now.year, now.month, now.day);
    expect(finance.calls, ['pay p1 15000050 118 $day', 'payouts p1']);
    expect(find.text(formatTenge(4999950, withTiyn: true)), findsOneWidget);
    expect(find.textContaining('№ 118'), findsOneWidget);
    expect(enabled(tester), isFalse, reason: 'the form is cleared');
  });

  testWidgets('more than owed can not be sent', (tester) async {
    await open(tester);
    await fill(tester, '200 000,01');
    expect(find.text('Сумма больше долга перед партнёром'), findsOneWidget);
    expect(enabled(tester), isFalse);
    await fill(tester, '200 000');
    expect(enabled(tester), isTrue);
  });

  testWidgets('a repeated order number → says so, keeps the form', (
    tester,
  ) async {
    final finance = await open(tester);
    finance.changeFailure = const PayoutDuplicateFailure();
    await fill(tester, '100');
    await confirm(tester);
    expect(find.textContaining('уже внесено'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(finance.calls.last, 'payouts p1');
  });

  testWidgets('nothing owed, no requisites', (tester) async {
    await open(tester, owed: 0, account: null);
    expect(find.byKey(const Key('payout-amount')), findsNothing);
    expect(find.textContaining('Долга нет'), findsOneWidget);
    expect(find.textContaining('Реквизиты не заполнены'), findsOneWidget);
    expect(find.text('Выплат ещё не было'), findsOneWidget);
  });
}

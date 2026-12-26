import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

void main() {
  api.WalletTransaction from(Map<String, dynamic> json) =>
      api.WalletTransaction.fromJson({
        'id': 't1',
        'createdAt': '2026-12-14T09:05:00Z',
        'sessionId': null,
        'method': null,
        'receiptUrl': null,
        ...json,
      });

  test('API → domain: type, signed amount, method, session', () {
    final topup = walletTransactionFromApi(
      from({'type': 'topup', 'amount': 500000, 'method': 'kaspi'}),
    );
    expect(topup.type, WalletTransactionType.topup);
    expect(topup.amount, 500000);
    expect(topup.method, TopupMethod.kaspi);

    final charging = walletTransactionFromApi(
      from({
        'type': 'charging',
        'amount': -26664,
        'sessionId': 'sess-1',
        'receiptUrl': 'https://zeus.kz/r/1.pdf',
      }),
    );
    expect(charging.amount, -26664);
    expect(charging.sessionId, 'sess-1');
    expect(charging.method, isNull);
    expect(charging.receiptUrl, 'https://zeus.kz/r/1.pdf');
    expect(topup.receiptUrl, isNull);
  });

  test('every API type has a domain value', () {
    for (final t in api.WalletTransactionTypeEnum.values) {
      expect(
        walletTransactionFromApi(
          from({'type': t.value, 'amount': 1}),
        ).type.name,
        t.value,
      );
    }
  });
}

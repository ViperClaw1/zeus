import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';

class _Wallet extends Fake implements api.WalletApi {
  @override
  Future<Response<api.Wallet>> getWallet({
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async => Response(
    requestOptions: RequestOptions(),
    data: api.Wallet(balance: 300, held: 50000),
  );
}

void main() {
  test('held money is shown, but cannot be spent', () async {
    final repo = WalletRepository(_Wallet());
    expect(await repo.balance(), 50300);
    expect(await repo.spendable(), 300);
  });
}

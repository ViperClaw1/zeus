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
  test('the balance is the wallet alone: no hold any more', () async {
    expect(await WalletRepository(_Wallet()).balance(), 300);
  });
}

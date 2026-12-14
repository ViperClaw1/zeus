import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(zeusApiProvider).getUsersApi()),
);

/// Wraps the generated UsersApi; every error leaves as [AppFailure].
class ProfileRepository {
  ProfileRepository(this._api);

  final api.UsersApi _api;

  /// `GET /me` → the phone for the profile header.
  Future<String> phone() =>
      _guard(() async => (await _api.getMe()).data!.phone);

  /// `DELETE /me` (App Store). 409 `balance_not_zero` while money is on it.
  Future<void> deleteAccount() => _guard(_api.deleteMe);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

final AutoDisposeFutureProvider<String> phoneProvider =
    FutureProvider.autoDispose<String>(
      (ref) => ref.watch(profileRepositoryProvider).phone(),
    );

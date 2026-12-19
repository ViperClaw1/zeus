import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(zeusApiProvider).getAuthApi(),
    ref.watch(tokenStorageProvider),
  ),
);

/// Admin login (`mode: admin`): the server puts the refresh token into the
/// httpOnly `zeus_rt` cookie, only the access token reaches the app.
/// Every error leaves as [AppFailure].
class AuthRepository {
  AuthRepository(this._api, this._storage);

  final api.AuthApi _api;
  final TokenStorage _storage;

  Future<void> requestOtp(String phone) =>
      _guard(() => _api.requestOtp(otpRequest: api.OtpRequest(phone: phone)));

  /// The server picks the role: admin or accountant. Neither →
  /// `role_mismatch` → [ForbiddenFailure].
  Future<Role> verify(String phone, String code) => _guard(() async {
    final res = await _api.verifyOtp(
      otpVerifyRequest: api.OtpVerifyRequest(
        phone: phone,
        code: code,
        mode: api.OtpVerifyRequestModeEnum.admin,
      ),
    );
    final tokens = res.data!;
    final role = Role.values.byName(tokens.role.value);
    await _storage.save(
      accessToken: tokens.accessToken,
      refreshToken: null,
      role: role,
    );
    return role;
  });

  /// Local sign-out always succeeds; the server revokes the cookie's token
  /// and clears the cookie (best effort).
  Future<void> logout() async {
    await _storage.clear();
    try {
      await _api.logout();
    } on Object catch (_) {
      // Offline: the token expires on its own (30 days).
    }
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

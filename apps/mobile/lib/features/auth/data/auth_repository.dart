import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    ref.watch(zeusApiProvider).getAuthApi(),
    ref.watch(tokenStorageProvider),
  ),
);

/// Wraps the generated AuthApi; every error leaves as [AppFailure].
class AuthRepository {
  AuthRepository(this._api, this._storage);

  final api.AuthApi _api;
  final TokenStorage _storage;

  /// [mode] is `client` or `partner`; partner numbers must be pre-registered.
  Future<void> requestOtp(String phone, Role mode) => _guard(() {
    final body = api.OtpRequest(phone: phone);
    return mode == Role.partner
        ? _api.requestPartnerOtp(otpRequest: body)
        : _api.requestOtp(otpRequest: body);
  });

  Future<Role> verify(String phone, String code, Role mode) => _guard(() async {
    final res = await _api.verifyOtp(
      otpVerifyRequest: api.OtpVerifyRequest(
        phone: phone,
        code: code,
        mode: api.OtpVerifyRequestModeEnum.values.byName(mode.name),
      ),
    );
    final tokens = res.data!;
    final role = Role.values.byName(tokens.role.value);
    await _storage.save(
      accessToken: tokens.accessToken,
      // null only for `mode: admin` (cookie, ADR-0015), never sent from mobile.
      refreshToken: tokens.refreshToken!,
      role: role,
    );
    return role;
  });

  /// Local sign-out always succeeds; revoking on the server is best effort.
  Future<void> logout() async {
    final refreshToken = await _storage.readRefreshToken();
    await _storage.clear();
    if (refreshToken == null) return;
    try {
      await _api.logout(
        refreshRequest: api.RefreshRequest(refreshToken: refreshToken),
      );
    } on Object catch (_) {
      // Offline or already revoked: the token expires on its own (30 days).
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

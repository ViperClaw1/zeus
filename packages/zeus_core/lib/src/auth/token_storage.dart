import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zeus_core/src/auth/role.dart';

/// Access token lives in memory only (15 min); refresh token and role go to
/// secure storage (Keychain / Android Keystore) so the app knows the role on
/// cold start without a network call.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _refreshKey = 'zeus.refresh';
  static const _roleKey = 'zeus.role';

  final FlutterSecureStorage _storage;

  String? accessToken;

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<Role?> readRole() async =>
      Role.tryParse(await _storage.read(key: _roleKey));

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required Role role,
  }) async {
    this.accessToken = accessToken;
    await _storage.write(key: _refreshKey, value: refreshToken);
    await _storage.write(key: _roleKey, value: role.name);
  }

  Future<void> clear() async {
    accessToken = null;
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _roleKey);
  }
}

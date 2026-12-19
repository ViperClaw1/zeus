import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:zeus_core/src/auth/role.dart';

/// Access token lives in memory only (15 min); refresh token and role go to
/// secure storage (Keychain / Android Keystore) so the app knows the role on
/// cold start without a network call.
///
/// [TokenStorage.memory] (admin web, ADR-0015): the refresh token is an
/// httpOnly cookie the app never sees, so nothing is persisted and the role
/// is kept in memory.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  TokenStorage.memory() : _storage = null;

  static const _refreshKey = 'zeus.refresh';
  static const _roleKey = 'zeus.role';

  final FlutterSecureStorage? _storage;

  String? accessToken;
  Role? _role;

  Future<String?> readRefreshToken() async => _storage?.read(key: _refreshKey);

  Future<Role?> readRole() async => _storage == null
      ? _role
      : Role.tryParse(await _storage.read(key: _roleKey));

  /// [refreshToken] is null only for the cookie session (admin web).
  Future<void> save({
    required String accessToken,
    required String? refreshToken,
    required Role role,
  }) async {
    this.accessToken = accessToken;
    _role = role;
    final storage = _storage;
    if (storage == null || refreshToken == null) return;
    await storage.write(key: _refreshKey, value: refreshToken);
    await storage.write(key: _roleKey, value: role.name);
  }

  Future<void> clear() async {
    accessToken = null;
    _role = null;
    await _storage?.delete(key: _refreshKey);
    await _storage?.delete(key: _roleKey);
  }
}

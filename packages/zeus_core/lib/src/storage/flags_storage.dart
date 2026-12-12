import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Device flags that outlive logout (unlike `TokenStorage.clear()`).
/// Secure storage only to avoid a second storage package for one flag.
class FlagsStorage {
  FlagsStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _onboardingKey = 'zeus.onboarding_seen';

  final FlutterSecureStorage _storage;

  Future<bool> readOnboardingSeen() async =>
      await _storage.read(key: _onboardingKey) == '1';

  Future<void> markOnboardingSeen() =>
      _storage.write(key: _onboardingKey, value: '1');
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Device flags that outlive logout (unlike `TokenStorage.clear()`).
/// Secure storage only to avoid a second storage package for two flags.
class FlagsStorage {
  FlagsStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const _onboardingKey = 'zeus.onboarding_seen';
  static const _languageKey = 'zeus.language';

  final FlutterSecureStorage _storage;

  Future<bool> readOnboardingSeen() async =>
      await _storage.read(key: _onboardingKey) == '1';

  Future<void> markOnboardingSeen() =>
      _storage.write(key: _onboardingKey, value: '1');

  /// The app language chosen in the settings (`ru`, `kk`); `null` — the
  /// device language.
  Future<String?> readLanguage() => _storage.read(key: _languageKey);

  Future<void> saveLanguage(String code) =>
      _storage.write(key: _languageKey, value: code);
}

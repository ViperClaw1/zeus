import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';

/// Read before `runApp` (see `bootstrap()`); `null` — the device language.
final initialLanguageProvider = Provider<String?>((ref) => null);

/// App language from «Настройки приложения»; `null` follows the device.
final languageProvider = NotifierProvider<LanguageController, Locale?>(
  LanguageController.new,
);

class LanguageController extends Notifier<Locale?> {
  static const supported = ['ru', 'kk'];

  @override
  Locale? build() {
    final code = ref.read(initialLanguageProvider);
    return supported.contains(code) ? Locale(code!) : null;
  }

  /// Switches at once; a failed write only means the device language comes
  /// back on the next cold start.
  Future<void> set(String code) async {
    state = Locale(code);
    try {
      await ref.read(flagsStorageProvider).saveLanguage(code);
    } on Object catch (_) {
      // Keychain / Keystore unavailable: not worth an error on screen.
    }
  }
}

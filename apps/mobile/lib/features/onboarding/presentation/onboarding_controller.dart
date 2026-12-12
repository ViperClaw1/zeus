import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';

/// Overridden in `bootstrap()` with the same instance the flag was read from.
final flagsStorageProvider = Provider<FlagsStorage>((ref) => FlagsStorage());

/// Read before `runApp` (see `bootstrap()`); `true` when not overridden, so
/// tests start on the login screen unless they ask for the onboarding.
final initialOnboardingSeenProvider = Provider<bool>((ref) => true);

/// Onboarding is shown once per install (spec auth), before the first login.
final onboardingSeenProvider = NotifierProvider<OnboardingSeen, bool>(
  OnboardingSeen.new,
);

class OnboardingSeen extends Notifier<bool> {
  @override
  bool build() => ref.read(initialOnboardingSeenProvider);

  /// Leaves the onboarding at once; a failed write only means it is shown
  /// again on the next cold start.
  Future<void> complete() async {
    state = true;
    try {
      await ref.read(flagsStorageProvider).markOnboardingSeen();
    } on Object catch (_) {
      // Keychain / Keystore unavailable: not worth an error on screen.
    }
  }
}

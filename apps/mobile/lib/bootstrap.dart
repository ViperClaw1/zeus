import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/app.dart';
import 'package:zeus_mobile/app/app_config_provider.dart';
import 'package:zeus_mobile/app/language_controller.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/app/push/push_messaging.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';

/// Reads the saved role, the onboarding flag and the language before the first frame, so
/// the router starts on the right screen without a splash. The access token
/// is fetched lazily: the first API call gets 401 and [AuthInterceptor]
/// refreshes.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = TokenStorage();
  final flags = FlagsStorage();
  final (role, onboardingSeen, language, push) = await (
    storage.readRole(),
    flags.readOnboardingSeen(),
    flags.readLanguage(),
    PushMessaging.init(),
  ).wait;
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        tokenStorageProvider.overrideWithValue(storage),
        initialRoleProvider.overrideWithValue(role),
        flagsStorageProvider.overrideWithValue(flags),
        initialOnboardingSeenProvider.overrideWithValue(onboardingSeen),
        pushMessagingProvider.overrideWithValue(push),
        initialLanguageProvider.overrideWithValue(language),
      ],
      child: const ZeusApp(),
    ),
  );
}

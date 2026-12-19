import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// One entry point for all flavors (web has no build flavors):
/// `--dart-define=FLAVOR=staging --dart-define=API_BASE_URL=https://…/api/v1`.
/// Defaults: dev against the local API.
///
/// Before the first frame the access token is restored from the refresh
/// cookie (ADR-0015): 200 → the page opens signed in, otherwise → login.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/v1',
  );
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        AppConfig(flavor: Flavor.values.byName(flavor), apiBaseUrl: apiBaseUrl),
      ),
    ],
  );
  final token = await container
      .read(authInterceptorProvider)
      .freshAccessToken();
  container.read(sessionProvider.notifier).state = token == null
      ? null
      : await container.read(tokenStorageProvider).readRole();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ZeusAdminApp(),
    ),
  );
}

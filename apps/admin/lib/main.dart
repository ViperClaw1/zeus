import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/app.dart';
import 'package:zeus_admin/app/app_config_provider.dart';
import 'package:zeus_core/zeus_core.dart';

/// One entry point for all flavors (web has no build flavors):
/// `--dart-define=FLAVOR=staging --dart-define=API_BASE_URL=https://…/api/v1`.
/// Defaults: dev against the local API.
void main() {
  const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/v1',
  );
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          AppConfig(
            flavor: Flavor.values.byName(flavor),
            apiBaseUrl: apiBaseUrl,
          ),
        ),
      ],
      child: const ZeusAdminApp(),
    ),
  );
}

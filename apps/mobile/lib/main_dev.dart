import 'dart:io' show Platform;

import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/bootstrap.dart';

/// Default: Prism mock on :4010 (`npx @stoplight/prism-cli mock
/// docs/specs/api/openapi.yaml -p 4010`, no /v1 prefix). Local API instead:
/// `--dart-define=API_BASE_URL=http://10.0.2.2:3000/v1`.
/// The Android emulator reaches the host machine at 10.0.2.2.
Future<void> main() {
  const override = String.fromEnvironment('API_BASE_URL');
  final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
  return bootstrap(
    AppConfig(
      flavor: Flavor.dev,
      apiBaseUrl: override.isNotEmpty ? override : 'http://$host:4010',
    ),
  );
}

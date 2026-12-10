import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/bootstrap.dart';

/// Default: local API on the host via `adb reverse tcp:3000 tcp:3000`
/// (works on both emulator and USB device). Override with
/// `--dart-define=API_BASE_URL=...`, e.g. Prism mock `http://localhost:4010`.
Future<void> main() {
  const override = String.fromEnvironment('API_BASE_URL');
  return bootstrap(
    AppConfig(
      flavor: Flavor.dev,
      apiBaseUrl: override.isNotEmpty ? override : 'http://localhost:3000/v1',
    ),
  );
}

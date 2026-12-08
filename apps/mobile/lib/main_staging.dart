import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/bootstrap.dart';

Future<void> main() => bootstrap(
  const AppConfig(
    flavor: Flavor.staging,
    apiBaseUrl: 'https://staging.zeus.kz/api/v1',
  ),
);

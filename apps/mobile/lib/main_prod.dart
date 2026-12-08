import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/bootstrap.dart';

void main() => bootstrap(
  const AppConfig(
    flavor: Flavor.prod,
    apiBaseUrl: 'https://zeus.kz/api/v1',
  ),
);

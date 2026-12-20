enum Flavor { dev, staging, prod }

/// Per-flavor settings, built in `main_<flavor>.dart` and injected at startup.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.sentryDsn = const String.fromEnvironment('SENTRY_DSN'),
  });

  final Flavor flavor;

  /// Includes the version prefix, e.g. `https://staging.zeus-energy.kz/api/v1`.
  final String apiBaseUrl;

  /// `--dart-define=SENTRY_DSN=...` (Codemagic group zeus_prod). Empty → off.
  final String sentryDsn;
}

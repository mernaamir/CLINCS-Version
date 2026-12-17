/// Compile-time environment, injected with
/// `--dart-define-from-file=env/<env>.json`.
abstract final class AppConfig {
  static const appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'prod');
  static const _productionUrl = 'https://clinics.findosystem.com/v1/clinic';
  static final baseUrl = const String.fromEnvironment(
    'BASE_URL',
    defaultValue: isProd ? _productionUrl : '',
  ).trim();

  static const isMock = appEnv == 'mock';
  static const isProd = appEnv == 'prod';

  static void validate() {
    if (appEnv.trim().isEmpty) {
      throw StateError(
        'APP_ENV is missing. Use --dart-define-from-file=env/prod.json.',
      );
    }
    if (isMock) throw StateError('Mock mode is disabled. Use env/prod.json.');

    if (baseUrl.isEmpty) {
      throw StateError('BASE_URL is missing for APP_ENV=$appEnv.');
    }

    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError(
        'BASE_URL must be an HTTP(S) API URL for APP_ENV=$appEnv.',
      );
    }
  }
}

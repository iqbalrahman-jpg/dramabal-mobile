enum AppEnvironment { local, staging, sandbox, production }

class AppConfig {
  const AppConfig({required this.environment, required this.baseUrl});

  final AppEnvironment environment;
  final String baseUrl;

  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'local',
  );

  static const String _baseUrlOverride = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  factory AppConfig.fromEnvironment() {
    final env = _parseEnvironment(_envName);
    final baseUrl = _baseUrlOverride.isNotEmpty
        ? _baseUrlOverride
        : _defaultBaseUrl(env);
    return AppConfig(environment: env, baseUrl: baseUrl);
  }

  static AppEnvironment _parseEnvironment(String raw) {
    switch (raw.toLowerCase()) {
      case 'staging':
        return AppEnvironment.staging;
      case 'sandbox':
        return AppEnvironment.sandbox;
      case 'production':
      case 'prod':
        return AppEnvironment.production;
      case 'local':
      default:
        return AppEnvironment.local;
    }
  }

  static String _defaultBaseUrl(AppEnvironment env) {
    switch (env) {
      case AppEnvironment.local:
        return 'http://localhost:3000';
      case AppEnvironment.staging:
        return 'https://dramabal-backend.vercel.app';
      case AppEnvironment.sandbox:
        return 'https://sandbox.example.com';
      case AppEnvironment.production:
        return 'https://api.example.com';
    }
  }
}

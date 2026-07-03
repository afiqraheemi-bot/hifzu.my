enum AppEnvironment { development, staging, production }

const _appEnv = String.fromEnvironment('APP_ENV', defaultValue: 'development');

// PRODUCTION BUILD: always pass --dart-define=API_BASE_URL=https://api.hifzu.my/v1
// STAGING BUILD:    --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://staging-api.hifzu.my/v1
const _apiUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000/api/v1',
);

class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final AppEnvironment environment;
  final String apiBaseUrl;

  static const current = AppConfig(
    environment: _appEnv == 'production'
        ? AppEnvironment.production
        : _appEnv == 'staging'
            ? AppEnvironment.staging
            : AppEnvironment.development,
    apiBaseUrl: _apiUrl,
  );
}

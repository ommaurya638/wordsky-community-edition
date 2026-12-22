import 'environment.dart';

/// Application configuration structure.
/// STRICT SECURITY RULE: This file holds non-sensitive configuration only.
/// NEVER store API keys, private credentials, or secrets here.
class AppConfig {
  final Environment environment;
  final String appName;
  final bool enableDebugLogs;

  const AppConfig({
    required this.environment,
    required this.appName,
    required this.enableDebugLogs,
  });

  bool get isProduction => environment == Environment.prod;
  bool get isDevelopment => environment == Environment.dev;

  factory AppConfig.development() {
    return const AppConfig(
      environment: Environment.dev,
      appName: 'WordSky Community (Dev)',
      enableDebugLogs: true,
    );
  }

  factory AppConfig.production() {
    return const AppConfig(
      environment: Environment.prod,
      appName: 'WordSky Community Edition',
      enableDebugLogs: false,
    );
  }
}

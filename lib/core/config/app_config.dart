import 'package:flutter/foundation.dart';

/// Supported runtime environments for the Bazaarly API.
enum AppEnvironment {
  production,
  local,
}

/// Centralized application and network environment configuration.
class AppConfig {
  AppConfig._();

  static const String _envName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const String _overrideBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  static const String _overrideServerUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: '',
  );

  static const String _prodServerUrl =
      'https://marketplace-api-rouge.vercel.app';
  static const String _localServerUrl = 'http://localhost:5000';
  static const String _androidEmulatorServerUrl = 'http://10.0.2.2:5000';

  static AppEnvironment get environment {
    switch (_envName.toLowerCase()) {
      case 'local':
      case 'dev':
      case 'development':
        return AppEnvironment.local;
      default:
        return AppEnvironment.production;
    }
  }

  /// Root host URL used for resolving static product images (`/uploads/...`).
  static String get serverUrl {
    if (_overrideServerUrl.isNotEmpty) {
      return _stripTrailingSlash(_overrideServerUrl);
    }
    if (environment == AppEnvironment.local) {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        return _androidEmulatorServerUrl;
      }
      return _localServerUrl;
    }
    return _prodServerUrl;
  }

  /// Versioned API base URL used by Dio.
  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) {
      return _stripTrailingSlash(_overrideBaseUrl);
    }
    return '$serverUrl/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 25);
  static const Duration tokenRefreshThreshold = Duration(seconds: 30);
  static const int defaultPageSize = 10;

  static String _stripTrailingSlash(String url) {
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}

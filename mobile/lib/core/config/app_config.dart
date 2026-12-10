import 'package:flutter/foundation.dart';

/// Konfigurasi runtime aplikasi dari `--dart-define`.
class AppConfig {
  const AppConfig._();

  static const String _rawEnv = String.fromEnvironment('APP_ENV', defaultValue: 'prod');
  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pos.syahridho.my.id',
  );
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static bool get isProd => _rawEnv.toLowerCase() == 'prod';

  static String get baseUrl {
    if (_rawBaseUrl.isNotEmpty) {
      return _rawBaseUrl.endsWith('/')
          ? _rawBaseUrl.substring(0, _rawBaseUrl.length - 1)
          : _rawBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}

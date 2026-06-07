import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static Map<String, String> get _env => dotenv.isInitialized ? dotenv.env : {};

  static String get baseUrl =>
      _env['API_BASE_URL'] ?? 'http://localhost/api/v1';

  static String get broadcastAuthUrl =>
      _env['BROADCAST_AUTH_URL'] ?? 'http://localhost:8000/broadcasting/auth';

  static String get reverbAppKey =>
      _env['REVERB_APP_KEY'] ?? 'pethaven-local-key';

  static String get reverbHost => _env['REVERB_HOST'] ?? 'localhost';

  static int get reverbPort => int.tryParse(_env['REVERB_PORT'] ?? '') ?? 8080;

  static String get reverbScheme => _env['REVERB_SCHEME'] ?? 'http';

  static String get googleMapsApiKey => _env['GOOGLE_MAPS_API_KEY'] ?? '';

  static Uri get reverbWebSocketUri {
    final wsScheme = reverbScheme == 'https' ? 'wss' : 'ws';

    return Uri(
      scheme: wsScheme,
      host: reverbHost,
      port: reverbPort,
      path: '/app/$reverbAppKey',
      queryParameters: const {
        'protocol': '7',
        'client': 'flutter',
        'version': '1.0.0',
        'flash': 'false',
      },
    );
  }

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}

import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get baseUrl => dotenv
      .get('BASE_URL', fallback: 'http://127.0.0.1:8000')
      .replaceFirst(RegExp(r'/+$'), '');
  static String get apiKey => dotenv.get('API_KEY', fallback: '');

  static void checkConfig() {
    print("Base URL: $baseUrl");
    print("API Key : ${apiKey.isNotEmpty ? 'DETECTED' : 'NOT FOUND'}");
  }
}

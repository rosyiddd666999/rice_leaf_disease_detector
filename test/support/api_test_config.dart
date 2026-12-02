import 'dart:io';

import 'package:dio/dio.dart';

class ApiTestConfig {
  final String baseUrl;
  final String apiKey;

  const ApiTestConfig({required this.baseUrl, required this.apiKey});

  static ApiTestConfig load() {
    const defineBase = String.fromEnvironment('API_BASE_URL');
    const defineKey = String.fromEnvironment('API_KEY');

    String? base = defineBase.isNotEmpty ? defineBase : null;
    String? key = defineKey.isNotEmpty ? defineKey : null;

    final envFile = File('.env');
    if (envFile.existsSync()) {
      final values = _parseEnv(envFile.readAsStringSync());
      base ??= values['BASE_URL'];
      key ??= values['API_KEY'];
    }

    base ??= 'http://127.0.0.1:8000';

    if (key == null || key.trim().isEmpty) {
      throw StateError(
        'API_KEY tidak ditemukan. Isi .env atau jalankan dengan '
        '--dart-define=API_KEY=...',
      );
    }

    return ApiTestConfig(
      baseUrl: base.replaceFirst(RegExp(r'/+$'), ''),
      apiKey: key.trim(),
    );
  }

  static Map<String, String> _parseEnv(String content) {
    final result = <String, String>{};

    for (final rawLine in content.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      final separator = line.indexOf('=');
      if (separator <= 0) continue;

      final name = line.substring(0, separator).trim();
      var value = line.substring(separator + 1).trim();

      final isDoubleQuoted = value.startsWith('"') && value.endsWith('"');
      final isSingleQuoted = value.startsWith("'") && value.endsWith("'");
      if (isDoubleQuoted || isSingleQuoted) {
        value = value.substring(1, value.length - 1);
      }

      result[name] = value;
    }

    return result;
  }

  Dio createDio({bool withAuth = true}) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        headers: {if (withAuth) 'X-API-Key': apiKey},
        validateStatus: (_) => true,
      ),
    );
  }
}

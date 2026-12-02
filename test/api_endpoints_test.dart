import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/api_test_config.dart';

const _allowedClasses = {
  'brown_spot',
  'healthy',
  'leaf_blast',
  'rice_hispa',
  'sheath_blight',
  'tungro',
  'unknown',
};

const _leafImage = 'docs/image-test/Healthy_rice_leaf (115).jpg';

DioMediaType _mediaTypeFor(String path) {
  final extension = path.split('.').last.toLowerCase();
  switch (extension) {
    case 'jpg':
    case 'jpeg':
      return DioMediaType('image', 'jpeg');
    case 'png':
      return DioMediaType('image', 'png');
    case 'webp':
      return DioMediaType('image', 'webp');
    default:
      return DioMediaType('application', 'octet-stream');
  }
}

Map<String, dynamic> _asMap(dynamic data) =>
    Map<String, dynamic>.from(data as Map);

void main() {
  late ApiTestConfig config;
  late Dio dio;
  late String googleId;
  late String email;
  String? predictedClass;

  const name = 'Petani Test';

  setUpAll(() {
    config = ApiTestConfig.load();
    dio = config.createDio();

    final stamp = DateTime.now().millisecondsSinceEpoch;
    googleId = '9$stamp';
    email = 'test-$stamp@example.com';
  });

  group('Public endpoints', () {
    test('GET / mengembalikan pesan berjalan', () async {
      final response = await dio.get('/');

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['message'], isA<String>());
      expect((body['message'] as String).toLowerCase(), contains('running'));
    });

    test('GET /health mengembalikan status ok', () async {
      final response = await dio.get('/health');

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      expect(_asMap(response.data)['status'], 'ok');
    });

    test('GET /ready siap melayani', () async {
      final response = await dio.get('/ready');

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['status'], 'ready');
      expect(body['checks']['model'], isTrue);
      expect(body['checks']['database'], isTrue);
    });

    test('GET /metrics mengembalikan teks prometheus', () async {
      final response = await dio.get('/metrics');

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      expect(response.data, isA<String>());
    });
  });

  group('Auth & profile', () {
    test('POST /auth membuat atau mengembalikan user', () async {
      final response = await dio.post(
        '/auth',
        data: FormData.fromMap({
          'google_id': googleId,
          'email': email,
          'name': name,
        }),
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['id'], isA<int>());
      expect(body['name'], name);
      expect(body['email'], email);
    });

    test('GET /profile mengembalikan profil user', () async {
      final response = await dio.get(
        '/profile',
        queryParameters: {'google_id': googleId},
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['id'], isA<int>());
      expect(body['name'], name);
      expect(body['email'], email);
    });

    test('POST /profile memperbarui lokasi', () async {
      final response = await dio.post(
        '/profile',
        data: FormData.fromMap({
          'google_id': googleId,
          'alamat': 'Desa Test, Sleman',
          'latitude': '-7.7956',
          'longitude': '110.3695',
        }),
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['alamat'], 'Desa Test, Sleman');
      expect((body['latitude'] as num).toDouble(), closeTo(-7.7956, 0.0001));
      expect((body['longitude'] as num).toDouble(), closeTo(110.3695, 0.0001));
    });

    test('GET /profile mempertahankan perubahan', () async {
      final response = await dio.get(
        '/profile',
        queryParameters: {'google_id': googleId},
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(body['alamat'], 'Desa Test, Sleman');
      expect((body['latitude'] as num).toDouble(), closeTo(-7.7956, 0.0001));
      expect((body['longitude'] as num).toDouble(), closeTo(110.3695, 0.0001));
    });
  });

  group('Prediction', () {
    test('POST /predict mengklasifikasi gambar daun', () async {
      final imageFile = File(_leafImage);
      expect(
        imageFile.existsSync(),
        isTrue,
        reason: 'Fixture gambar tidak ditemukan: $_leafImage',
      );

      final response = await dio.post(
        '/predict',
        data: FormData.fromMap({
          'file': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'healthy_leaf.jpg',
            contentType: _mediaTypeFor(_leafImage),
          ),
          'google_id': googleId,
          'email': email,
          'name': name,
          'alamat': 'Desa Test, Sleman',
          'latitude': '-7.7956',
          'longitude': '110.3695',
        }),
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      final body = _asMap(response.data);
      expect(_allowedClasses, contains(body['predicted_class']));
      expect(body['confidence'], isA<num>());
      expect(body['all_probabilities'], isA<Map>());
      expect(body['feedback'], isA<String>());
      expect((body['feedback'] as String).isNotEmpty, isTrue);
      expect(body['image_url'], isA<String>());
      expect((body['image_url'] as String).isNotEmpty, isTrue);

      predictedClass = body['predicted_class'] as String;
    });

    test('POST /predict menolak request tanpa file', () async {
      final response = await dio.post(
        '/predict',
        data: FormData.fromMap({
          'google_id': googleId,
          'email': email,
          'name': name,
        }),
      );

      expect(response.statusCode, 422, reason: 'body: ${response.data}');
    });

    test('POST /predict menolak MIME tidak didukung', () async {
      final imageFile = File(_leafImage);

      final response = await dio.post(
        '/predict',
        data: FormData.fromMap({
          'file': await MultipartFile.fromFile(
            imageFile.path,
            filename: 'catatan.txt',
            contentType: DioMediaType('text', 'plain'),
          ),
          'google_id': googleId,
          'email': email,
          'name': name,
        }),
      );

      expect(response.statusCode, 415, reason: 'body: ${response.data}');
    });
  });

  group('History', () {
    test('GET /history memfilter berdasarkan user_id', () async {
      final response = await dio.get(
        '/history',
        queryParameters: {'user_id': googleId},
      );

      expect(response.statusCode, 200, reason: 'body: ${response.data}');
      expect(response.data, isA<List>());

      final items = (response.data as List)
          .map((item) => _asMap(item))
          .toList();

      for (final item in items) {
        expect(item['id'], isA<int>());
        expect(item['user_id'], isA<int>());
        expect(item['user_name'], isA<String>());
        expect(item['image_url'], isA<String>());
        expect(item['predicted_class'], isA<String>());
        expect(item['confidence'], isA<num>());
        expect(item['feedback'], isA<String>());
        expect(item['created_at'], isA<String>());
      }

      if (predictedClass != null && predictedClass != 'unknown') {
        expect(
          items.any((item) => item['predicted_class'] == predictedClass),
          isTrue,
          reason: 'Prediksi "$predictedClass" tidak tersimpan di history',
        );
      }
    });
  });

  group('Authentication guard', () {
    test('GET /profile tanpa API key ditolak 401', () async {
      final anonymous = config.createDio(withAuth: false);
      final response = await anonymous.get(
        '/profile',
        queryParameters: {'google_id': googleId},
      );

      expect(response.statusCode, 401, reason: 'body: ${response.data}');
    });

    test('GET /profile dengan API key salah ditolak 401', () async {
      final response = await dio.get(
        '/profile',
        queryParameters: {'google_id': googleId},
        options: Options(headers: {'X-API-Key': 'invalid-key'}),
      );

      expect(response.statusCode, 401, reason: 'body: ${response.data}');
    });

    test('POST /predict dengan API key salah ditolak 401', () async {
      final response = await dio.post(
        '/predict',
        data: FormData.fromMap({
          'google_id': googleId,
          'email': email,
          'name': name,
        }),
        options: Options(headers: {'X-API-Key': 'invalid-key'}),
      );

      expect(response.statusCode, 401, reason: 'body: ${response.data}');
    });

    test('GET /profile untuk user tidak dikenal mengembalikan 404', () async {
      final response = await dio.get(
        '/profile',
        queryParameters: {'google_id': 'google-id-tidak-ada'},
      );

      expect(response.statusCode, 404, reason: 'body: ${response.data}');
    });
  });
}

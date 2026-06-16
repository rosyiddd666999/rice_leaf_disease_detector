import 'dart:io';
import 'package:dio/dio.dart';
import '../models/model.dart';
import '../core/config.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<ProfileResponse?> authUser({
    required String googleId,
    required String email,
    required String name,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "google_id": googleId,
        "email": email,
        "name": name,
      });
      Response response = await _dio.post(
        "${AppConfig.baseUrl}/auth",
        data: formData,
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );
      return ProfileResponse.fromJson(response.data);
    } catch (e) {
      print("Auth Error: $e");
      return null;
    }
  }

  Future<PredictionResponse?> uploadAndAnalyze({
    required File imageFile,
    required String googleId,
    required String email,
    required String name,
    String? alamat,
    double? latitude,
    double? longitude,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(imageFile.path),
        "google_id": googleId,
        "email": email,
        "name": name,
        "alamat": alamat ?? "Ponorogo",
        "latitude": (latitude ?? "0.0").toString(),
        "longitude": (longitude ?? "0.0").toString(),
      });

      Response response = await _dio.post(
        "${AppConfig.baseUrl}/predict",
        data: formData,
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );

      return PredictionResponse.fromJson(response.data);
    } catch (e) {
      print("BFF Error: $e");
      if (e is DioException) {
        print("Response data: ${e.response?.data}");
      }
      return null;
    }
  }

  Future<List<HistoryItem>> getHistory(String googleId) async {
    try {
      Response response = await _dio.get(
        "${AppConfig.baseUrl}/history",
        queryParameters: {"google_id": googleId},
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );
      return (response.data as List)
          .map((i) => HistoryItem.fromJson(i))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<ProfileResponse?> getProfile(String googleId) async {
    try {
      Response response = await _dio.get(
        "${AppConfig.baseUrl}/profile",
        queryParameters: {"google_id": googleId},
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );
      return ProfileResponse.fromJson(response.data);
    } catch (e) {
      print("Get Profile Error: $e");
      return null;
    }
  }

  Future<ProfileResponse?> updateProfile({
    required String googleId,
    String? alamat,
    double? latitude,
    double? longitude,
  }) async {
    final url = "${AppConfig.baseUrl}/profile";
    try {
      final formMap = <String, dynamic>{"google_id": googleId};
      if (alamat != null) formMap["alamat"] = alamat;
      if (latitude != null) formMap["latitude"] = latitude;
      if (longitude != null) formMap["longitude"] = longitude;

      final formData = FormData.fromMap(formMap);

      final response = await _dio.post(
        url,
        data: formData,
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );

      return ProfileResponse.fromJson(response.data);
    } catch (e) {
      // Print detailed debug info for 404 and other failures
      print('Update Profile Error: $e');

      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;
        print('Update Profile Debug:');
        print('  URL: $url');
        print('  Status: $statusCode');
        print('  Response data: $responseData');
        print('  Request headers: ${e.requestOptions.headers}');
        print('  Request query: ${e.requestOptions.queryParameters}');
      }

      return null;
    }
  }
}

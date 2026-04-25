import 'dart:io';
import 'package:dio/dio.dart';
import 'model.dart';
import 'config.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<PredictionResponse?> uploadAndAnalyze({
    required File imageFile,
    required String googleId,
    required String email,
    required String name,
    String? alamat,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(imageFile.path),
        "google_id": googleId,
        "email": email,
        "name": name,
        "alamat": alamat ?? "Ponorogo",
      });

      Response response = await _dio.post(
        "${AppConfig.baseUrl}/predict",
        data: formData,
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );

      return PredictionResponse.fromJson(response.data);
    } catch (e) {
      print("BFF Error: $e");
      return null;
    }
  }

  Future<List<HistoryItem>> getHistory() async {
    try {
      Response response = await _dio.get(
        "${AppConfig.baseUrl}/history",
        options: Options(headers: {"x-api-key": AppConfig.apiKey}),
      );
      return (response.data as List).map((i) => HistoryItem.fromJson(i)).toList();
    } catch (e) {
      return [];
    }
  }
}
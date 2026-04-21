import 'dart:io';
import 'package:dio/dio.dart';
import 'model.dart';

class ApiService {
  final Dio _dio = Dio();
  
  // Ganti dengan URL Railway kamu
  final String _baseUrl = "https://your-project.up.railway.app";
  final String _apiKey = "adalah"; // Sesuaikan dengan API_KEY di Railway

  Future<PredictionResponse?> uploadImage(File imageFile) async {
    try {
      String fileName = imageFile.path.split('/').last;

      // Persiapkan data multipart
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(imageFile.path, filename: fileName),
      });

      // Kirim request
      Response response = await _dio.post(
        "$_baseUrl/predict",
        data: formData,
        options: Options(
          headers: {
            "x-api-key": _apiKey, // FastAPI otomatis baca x-api-key
          },
        ),
      );

      if (response.statusCode == 200) {
        return PredictionResponse.fromJson(response.data);
      }
    } catch (e) {
      print("Error API: $e");
    }
    return null;
  }
}
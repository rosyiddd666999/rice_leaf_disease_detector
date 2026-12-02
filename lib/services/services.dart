import 'dart:io';
import 'package:dio/dio.dart';
import '../models/model.dart';
import '../core/config.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final int? retryAfter;

  ApiException(this.message, {this.statusCode, this.retryAfter});

  @override
  String toString() => message;
}

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      headers: {"X-API-Key": AppConfig.apiKey},
    ),
  );

  Never _throwError(DioException e) {
    final response = e.response;
    final status = response?.statusCode;
    final data = response?.data;

    String? detail;
    if (data is Map) {
      final rawDetail = data['detail'];
      if (rawDetail is String) {
        detail = rawDetail;
      } else if (rawDetail is List && rawDetail.isNotEmpty) {
        final first = rawDetail.first;
        if (first is Map && first['msg'] is String) {
          detail = first['msg'] as String;
        }
      }
    }

    final retryAfter = int.tryParse(
      response?.headers.value('retry-after') ?? '',
    );

    String message;
    if (status == 400) {
      message = detail ?? 'Gambar tidak valid atau rusak.';
    } else if (status == 401) {
      message = 'API key tidak valid atau tidak ditemukan.';
    } else if (status == 404) {
      message = detail ?? 'Data tidak ditemukan.';
    } else if (status == 413) {
      message = 'Ukuran gambar melebihi batas 5 MB.';
    } else if (status == 415) {
      message = 'Format gambar tidak didukung. Gunakan JPG, PNG, atau WEBP.';
    } else if (status == 422) {
      message = detail ?? 'Data yang dikirim tidak valid.';
    } else if (status == 429) {
      message = retryAfter != null
          ? 'Terlalu banyak permintaan. Coba lagi dalam $retryAfter detik.'
          : 'Terlalu banyak permintaan. Coba lagi beberapa saat lagi.';
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      message = 'Koneksi ke server timeout. Periksa jaringan Anda.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'Tidak dapat terhubung ke server.';
    } else {
      message = detail ?? 'Terjadi kesalahan (kode ${status ?? '-'}).';
    }

    throw ApiException(message, statusCode: status, retryAfter: retryAfter);
  }

  Future<ProfileResponse> authUser({
    required String googleId,
    required String email,
    required String name,
  }) async {
    try {
      final formData = FormData.fromMap({
        "google_id": googleId,
        "email": email,
        "name": name,
      });
      final response = await _dio.post(
        "${AppConfig.baseUrl}/auth",
        data: formData,
      );
      return ProfileResponse.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      _throwError(e);
    }
  }

  Future<PredictionResponse> uploadAndAnalyze({
    required File imageFile,
    required String googleId,
    required String email,
    required String name,
    String? alamat,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formMap = <String, dynamic>{
        "file": await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(Platform.pathSeparator).last,
        ),
        "google_id": googleId,
        "email": email,
        "name": name,
      };

      if (alamat != null && alamat.trim().isNotEmpty) {
        formMap["alamat"] = alamat.trim();
      }
      if (latitude != null) formMap["latitude"] = latitude.toString();
      if (longitude != null) formMap["longitude"] = longitude.toString();

      final response = await _dio.post(
        "${AppConfig.baseUrl}/predict",
        data: FormData.fromMap(formMap),
      );

      return PredictionResponse.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      _throwError(e);
    }
  }

  Future<List<HistoryItem>> getHistory(String googleId) async {
    try {
      final response = await _dio.get(
        "${AppConfig.baseUrl}/history",
        queryParameters: {"user_id": googleId},
      );
      return (response.data as List)
          .map((i) => HistoryItem.fromJson(Map<String, dynamic>.from(i)))
          .toList();
    } on DioException catch (e) {
      _throwError(e);
    }
  }

  Future<ProfileResponse> getProfile(String googleId) async {
    try {
      final response = await _dio.get(
        "${AppConfig.baseUrl}/profile",
        queryParameters: {"google_id": googleId},
      );
      return ProfileResponse.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      _throwError(e);
    }
  }

  Future<ProfileResponse> updateProfile({
    required String googleId,
    String? alamat,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formMap = <String, dynamic>{"google_id": googleId};
      if (alamat != null) formMap["alamat"] = alamat;
      if (latitude != null) formMap["latitude"] = latitude.toString();
      if (longitude != null) formMap["longitude"] = longitude.toString();

      final response = await _dio.post(
        "${AppConfig.baseUrl}/profile",
        data: FormData.fromMap(formMap),
      );

      return ProfileResponse.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      _throwError(e);
    }
  }
}

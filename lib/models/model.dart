class PredictionResponse {
  final String predictedClass;
  final double confidence;
  final String feedback;
  final String? imageUrl;

  PredictionResponse({
    required this.predictedClass,
    required this.confidence,
    required this.feedback,
    this.imageUrl,
  });

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    return PredictionResponse(
      predictedClass: json['predicted_class'] ?? 'Sehat',
      confidence: (json['confidence'] as num).toDouble(),
      feedback: json['feedback'] ?? 'Saran tidak tersedia.',
      imageUrl: json['image_url'],
    );
  }
}

class HistoryItem {
  final int id;
  final String userName;
  final String predictedClass;
  final double confidence;
  final String feedback;
  final String imageUrl;
  final String createdAt;
  final String? alamat;
  final double? latitude;
  final double? longitude;

  HistoryItem({
    required this.id,
    required this.userName,
    required this.predictedClass,
    required this.confidence,
    required this.feedback,
    required this.imageUrl,
    required this.createdAt,
    this.alamat,
    this.latitude,
    this.longitude,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'],
      userName: json['user_name'] ?? 'Nama pengguna tidak tersedia',
      predictedClass: json['predicted_class'],
      confidence: (json['confidence'] as num).toDouble(),
      feedback: json['feedback'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: json['created_at'] ?? '',
      alamat: json['alamat'],
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
    );
  }
}

class ProfileResponse {
  final String name;
  final String email;
  final String? alamat;
  final double? latitude;
  final double? longitude;

  ProfileResponse({
    required this.name,
    required this.email,
    this.alamat,
    this.latitude,
    this.longitude,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      name: json['name'] ?? 'Nama tidak tersedia',
      email: json['email'] ?? 'Email tidak tersedia',
      alamat: json['alamat'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}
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
  final String predictedClass;
  final double confidence;
  final String feedback;
  final String imageUrl;
  final String createdAt;
  final String? alamat;

  HistoryItem({
    required this.id,
    required this.predictedClass,
    required this.confidence,
    required this.feedback,
    required this.imageUrl,
    required this.createdAt,
    this.alamat,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'],
      predictedClass: json['predicted_class'],
      confidence: (json['confidence'] as num).toDouble(),
      feedback: json['feedback'] ?? '',
      imageUrl: json['image_url'] ?? '',
      createdAt: json['created_at'] ?? '',
      alamat: json['alamat'],
    );
  }
}
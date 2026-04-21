class PredictionResponse {
  final String predictedClass;
  final double confidence;
  final Map<String, double> allProbabilities;

  PredictionResponse({
    required this.predictedClass,
    required this.confidence,
    required this.allProbabilities,
  });

  // Memetakan JSON dari API ke Object Dart
  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    return PredictionResponse(
      predictedClass: json['predicted_class'],
      confidence: json['confidence'].toDouble(),
      allProbabilities: Map<String, double>.from(json['all_probabilities']),
    );
  }
}
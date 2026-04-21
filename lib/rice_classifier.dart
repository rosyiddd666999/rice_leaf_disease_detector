import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class RiceClassifier {
  late Interpreter _interpreter;
  List<String> labels = [];

  // Load model dan label saat aplikasi dimulai
  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/rice_leaf_model.tflite');
      // Load labels dari assets/labels.txt
      labels = await _loadLabels();
    } catch (e) {
      if (kDebugMode) {
        print('Gagal load model: $e');
      }
    }
  }

  Future<List<String>> _loadLabels() async {
    String labelsString = await rootBundle.loadString('assets/rice_leaf_labels.txt');
    return labelsString.split('\n').where((e) => e.isNotEmpty).toList();
  }

  // Fungsi Prediksi
  Future<Map<String, double>> predictImage(img.Image image) async {
    // 1. Preprocessing Gambar
    // Resize gambar ke 224x224 (sesuai input model Anda)
    img.Image resizedImage = img.copyResize(image, width: 224, height: 224);
    
    // Normalisasi pixel (0-255 menjadi 0.0-1.0) sesuai training di Colab (rescale=1./255)
    List<double> input = [];
    for (var pixel in resizedImage.getBytes()) {
      input.add(pixel / 255.0);
    }
    
    // Reshape input menjadi [1, 224, 224, 3]
    // Input shape model Anda: (1, 224, 224, 3)
    var inputBuffer = Float32List(1 * 224 * 224 * 3);
    inputBuffer.setRange(0, input.length, input);
    var inputShape = [1, 224, 224, 3];

    // Output shape: [1, 6] karena ada 6 kelas
    var outputShape = [1, 6];
    var outputBuffer = Float32List(1 * 6);

    // 2. Run Inference
    _interpreter.run(inputBuffer.reshape(inputShape), outputBuffer.reshape(outputShape));

    // 3. Post-processing (Mencari kelas dengan probabilitas tertinggi)
    Map<String, double> results = {};
    for (int i = 0; i < labels.length; i++) {
      results[labels[i]] = outputBuffer[i];
    }

    // Urutkan berdasarkan probabilitas tertinggi
    var sortedKeys = results.keys.toList(growable: false)
      ..sort((k1, k2) => results[k2]!.compareTo(results[k1]!));
    
    // Return hasil teratas
    return {sortedKeys.first: results[sortedKeys.first]!};
  }
  
  void close() {
    _interpreter.close();
  }
}
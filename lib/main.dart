import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import 'rice_classifier.dart'; // Import class classifier Anda

void main() {
  runApp(const RiceLeafApp());
}

class RiceLeafApp extends StatelessWidget {
  const RiceLeafApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rice Leaf Classifier',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const ClassifierScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ClassifierScreen extends StatefulWidget {
  const ClassifierScreen({super.key});

  @override
  State<ClassifierScreen> createState() => _ClassifierScreenState();
}

class _ClassifierScreenState extends State<ClassifierScreen> {
  final RiceClassifier _classifier = RiceClassifier();
  final ImagePicker _picker = ImagePicker();
  
  File? _selectedImage;
  String _prediction = '';
  double _confidence = 0.0;
  bool _isLoading = false;
  String? _selectedLabel; // Untuk validasi manual (opsional)
  
  // Label sesuai dataset Anda (sesuaikan urutan dengan labels.txt)
  final List<String> _groundTruthLabels = [
    'brown_spot',
    'healthy', 
    'leaf_blast',
    'rice_hispa',
    'sheath_blight',
    'tungro'
  ];

  @override
  void initState() {
    super.initState();
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    setState(() => _isLoading = true);
    await _classifier.loadModel();
    setState(() => _isLoading = false);
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _prediction = '';
        _confidence = 0.0;
      });
      await _predictImage();
    }
  }

  Future<void> _predictImage() async {
    if (_selectedImage == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Decode image untuk preprocessing
      final bytes = await _selectedImage!.readAsBytes();
      final decodedImage = img.decodeImage(bytes);
      
      if (decodedImage != null) {
        // Prediksi menggunakan classifier
        final result = await _classifier.predictImage(decodedImage);
        
        setState(() {
          _prediction = result.keys.first;
          _confidence = result.values.first;
        });
      }
    } catch (e) {
      setState(() {
        _prediction = 'Error: ${e.toString()}';
        _confidence = 0.0;
      });
      print('Prediction error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Fungsi opsional untuk validasi manual
  bool? _checkPrediction() {
    if (_prediction.isEmpty || _selectedLabel == null) return null;
    return _prediction.toLowerCase() == _selectedLabel!.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌾 Rice Leaf Classifier'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeModel,
            tooltip: 'Reload Model',
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Area Preview Gambar
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('📷 Pilih Gambar Daun Padi', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    
                    if (_selectedImage != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _selectedImage!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.image, size: 80, color: Colors.grey),
                      ),
                    
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: Text(_isLoading ? 'Memproses...' : 'Pilih Gambar'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Area Hasil Prediksi
            if (_prediction.isNotEmpty) ...[
              Card(
                elevation: 4,
                color: _checkPrediction() == true 
                    ? Colors.green.shade50 
                    : _checkPrediction() == false 
                        ? Colors.red.shade50 
                        : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.psychology, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text('Hasil Prediksi', 
                              style: Theme.of(context).textTheme.titleLarge),
                        ],
                      ),
                      const Divider(),
                      
                      // Nama Prediksi
                      ListTile(
                        leading: const Icon(Icons.label, color: Colors.green),
                        title: const Text('Kelas Terprediksi'),
                        subtitle: Text(
                          _prediction.replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        trailing: Chip(
                          label: Text('${(_confidence * 100).toStringAsFixed(1)}%'),
                          backgroundColor: Colors.blue.shade100,
                        ),
                      ),
                      
                      // Progress bar confidence
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Confidence:', style: TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: _confidence,
                              backgroundColor: Colors.grey[300],
                              color: _confidence > 0.7 
                                  ? Colors.green 
                                  : _confidence > 0.4 
                                      ? Colors.orange 
                                      : Colors.red,
                              minHeight: 8,
                            ),
                          ],
                        ),
                      ),
                      
                      // Validasi Manual (Opsional)
                      const SizedBox(height: 16),
                      const Text('✅ Validasi Hasil (Opsional)', 
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedLabel,
                        hint: const Text('Pilih label sebenarnya...'),
                        items: _groundTruthLabels.map((label) {
                          return DropdownMenuItem(
                            value: label,
                            child: Text(label.replaceAll('_', ' ').toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedLabel = value);
                        },
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                      ),
                      
                      // Indikator Benar/Salah
                      if (_checkPrediction() != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _checkPrediction()! 
                                ? Colors.green.shade100 
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _checkPrediction()! 
                                  ? Colors.green 
                                  : Colors.red,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _checkPrediction()! 
                                    ? Icons.check_circle 
                                    : Icons.error,
                                color: _checkPrediction()! 
                                    ? Colors.green 
                                    : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _checkPrediction()!
                                      ? '✅ Prediksi BENAR!'
                                      : '❌ Prediksi SALAH!\n'
                                          'Seharusnya: ${_selectedLabel?.replaceAll('_', ' ').toUpperCase()}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _checkPrediction()! 
                                        ? Colors.green.shade900 
                                        : Colors.red.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            
            // Info Kelas
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📋 Daftar Kelas', 
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _groundTruthLabels.map((label) {
                        return Chip(
                          label: Text(label.replaceAll('_', ' ')),
                          avatar: CircleAvatar(
                            backgroundColor: Colors.green,
                            child: Text(
                              '${_groundTruthLabels.indexOf(label) + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _classifier.close();
    super.dispose();
  }
}
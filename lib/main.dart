import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'services.dart';
import 'model.dart';

void main() => runApp(const MaterialApp(home: RiceApp()));

class RiceApp extends StatefulWidget {
  const RiceApp({super.key});

  @override
  State<RiceApp> createState() => _RiceAppState();
}

class _RiceAppState extends State<RiceApp> {
  File? _image;
  final _picker = ImagePicker();
  final _apiService = ApiService();
  PredictionResponse? _result;
  bool _isLoading = false;

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 500);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = null;
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;
    setState(() => _isLoading = true);

    final res = await _apiService.uploadImage(_image!);
    
    setState(() {
      _result = res;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rice Disease Detector")),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _image == null 
                  ? const Text("Belum ada gambar.") 
                  : Image.file(_image!, height: 250),
              
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _pickImage, child: const Text("Pilih Gambar")),
              
              const SizedBox(height: 10),
              if (_image != null && !_isLoading)
                ElevatedButton(
                  onPressed: _analyzeImage, 
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text("Analisis Sekarang", style: TextStyle(color: Colors.white)),
                ),

              if (_isLoading) const CircularProgressIndicator(),

              if (_result != null) ...[
                const SizedBox(height: 30),
                Text("Hasil: ${_result!.predictedClass}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text("Confidence: ${_result!.confidence}%"),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import '../models/disease_result.dart';
import 'ai_service_base.dart';

class AIServiceImpl implements AIService {
  Interpreter? _interpreter;
  final List<String> _labels = ["Downy Mildew", "Healthy Leaf", "Rust"];

  @override
  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/crop_doctor.tflite');
      print('Native Model loaded successfully');
    } catch (e) {
      print('Failed to load native model: $e');
    }
  }

  @override
  Future<DiseaseResult> predict(Uint8List imageBytes) async {
    if (_interpreter == null) await loadModel();
    if (_interpreter == null) throw Exception("Model failed to load.");

    try {
      final decodedImage = img.decodeImage(imageBytes);
      if (decodedImage == null) throw Exception("Failed to decode image");
      
      final resizedImage = img.copyResize(decodedImage, width: 224, height: 224);
      var input = List.generate(1, (i) => List.generate(224, (y) => List.generate(224, (x) => List.filled(3, 0.0))));
      
      for (int y = 0; y < 224; y++) {
        for (int x = 0; x < 224; x++) {
          final pixel = resizedImage.getPixel(x, y);
          input[0][y][x][0] = pixel.r / 255.0;
          input[0][y][x][1] = pixel.g / 255.0;
          input[0][y][x][2] = pixel.b / 255.0;
        }
      }

      var output = List.generate(1, (i) => List.filled(_labels.length, 0.0));
      _interpreter!.run(input, output);

      final probabilities = output[0];
      int maxIndex = probabilities.indexOf(probabilities.reduce((a, b) => a > b ? a : b));
      
      return DiseaseResult.mock(_labels[maxIndex], probabilities[maxIndex]);
    } catch (e) {
      print('Local prediction error: $e');
      return DiseaseResult.mock("Unknown Error", 0.0);
    }
  }

  @override
  void dispose() {
    _interpreter?.close();
  }
}

AIService getService() => AIServiceImpl();

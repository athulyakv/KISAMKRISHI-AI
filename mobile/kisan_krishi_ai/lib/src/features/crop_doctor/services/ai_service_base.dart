import 'dart:typed_data';
import '../models/disease_result.dart';

abstract class AIService {
  Future<void> loadModel();
  Future<DiseaseResult> predict(Uint8List imageBytes);
  void dispose();
}

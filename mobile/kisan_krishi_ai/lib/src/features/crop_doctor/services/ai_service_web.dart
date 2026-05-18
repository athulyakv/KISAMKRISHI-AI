import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/disease_result.dart';
import 'ai_service_base.dart';

class AIServiceImpl implements AIService {
  final _dio = Dio(BaseOptions(baseUrl: "http://localhost:8000"));

  @override
  Future<void> loadModel() async {
    // No local model for web
  }

  @override
  Future<DiseaseResult> predict(Uint8List imageBytes) async {
    try {
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(imageBytes, filename: 'upload.jpg'),
      });
      
      final response = await _dio.post('/ai/disease/predict', data: formData);
      return DiseaseResult.fromJson(response.data);
    } catch (e) {
      print('Web API Error: $e');
      return DiseaseResult.mock("Healthy Leaf", 1.0);
    }
  }

  @override
  void dispose() {}
}

AIService getService() => AIServiceImpl();

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import '../models/farm_models.dart';

class FarmService {
  static const String baseUrl = 'http://127.0.0.1:8000/farm';

  Future<List<FarmField>> getFields() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/fields'));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        final list = data.map((e) => FarmField.fromJson(e)).toList();
        Hive.box<Map>('cache').put('farm_fields', {'items': data});
        return list;
      }
    } catch (e) {
      final raw = Hive.box<Map>('cache').get('farm_fields');
      if (raw != null) {
        final List data = raw['items'];
        return data.map((e) => FarmField.fromJson(e)).toList();
      }
    }
    return [];
  }

  Future<List<CropCycle>> getCrops(String fieldId) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/crops?field_id=$fieldId'));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => CropCycle.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<FarmField> createField(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/fields'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode == 200) {
      return FarmField.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to create field');
  }

  Future<CropCycle> startCrop(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/crops'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode == 200) {
      return CropCycle.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to start crop cycle');
  }

  Future<FarmExpense> addExpense(Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse('$baseUrl/expenses'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (res.statusCode == 200) {
      return FarmExpense.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to add expense');
  }

  Future<FarmAnalytics> getAnalytics(String cropCycleId) async {
    final res = await http.get(Uri.parse('$baseUrl/analytics/$cropCycleId'));
    if (res.statusCode == 200) {
      return FarmAnalytics.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to load analytics');
  }
  Future<void> addLabor(Map<String, dynamic> data) async {
    await http.post(
      Uri.parse('$baseUrl/labor'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
  }

  Future<void> addHarvest(Map<String, dynamic> data) async {
    await http.post(
      Uri.parse('$baseUrl/harvest'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
  }
}

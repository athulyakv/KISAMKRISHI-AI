import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/irrigation/services/weather_service.dart';

final weatherProvider = FutureProvider<WeatherData>((ref) async {
  return WeatherService().getCurrentWeather();
});

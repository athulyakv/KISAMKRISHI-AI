import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temp;
  final double humidity;
  final double rainProb;
  final String condition;

  WeatherData({required this.temp, required this.humidity, required this.rainProb, required this.condition});
}

class WeatherForecast {
  final DateTime date;
  final double temp;
  final String condition;
  final double rainProb;

  WeatherForecast({required this.date, required this.temp, required this.condition, required this.rainProb});
}

class WeatherService {
  // Current key provided by user: 128668e35e9d17be6371a39f6086f221
  static const String _apiKey = '128668e35e9d17be6371a39f6086f221';

  Future<WeatherData> getCurrentWeather() async {
    try {
      final position = await _getPosition();
      if (position == null) return _fallbackCurrent('Location error');

      final url = 'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric';
      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final clouds = data['clouds']?['all'] ?? 0;
        return WeatherData(
          temp: (data['main']['temp'] as num).toDouble(),
          humidity: (data['main']['humidity'] as num).toDouble(),
          rainProb: clouds > 50 ? 0.6 : 0.1,
          condition: data['weather'][0]['main'],
        );
      }
      return _fallbackCurrent('API Error');
    } catch (e) {
      return _fallbackCurrent(e.toString());
    }
  }

  Future<List<WeatherForecast>> get5DayForecast() async {
    try {
      final position = await _getPosition();
      if (position == null) return _fallbackForecast();

      final url = 'https://api.openweathermap.org/data/2.5/forecast?lat=${position.latitude}&lon=${position.longitude}&appid=$_apiKey&units=metric';
      final res = await http.get(Uri.parse(url));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List<WeatherForecast> forecasts = [];
        final list = data['list'] as List;
        
        // Take 1 reading per day (every 8th index as API provides 3-hour intervals)
        for (int i = 0; i < list.length; i += 8) {
          final item = list[i];
          forecasts.add(WeatherForecast(
            date: DateTime.parse(item['dt_txt']),
            temp: (item['main']['temp'] as num).toDouble(),
            condition: item['weather'][0]['main'],
            rainProb: (item['pop'] as num).toDouble(),
          ));
        }
        return forecasts;
      }
      return _fallbackForecast();
    } catch (e) {
      return _fallbackForecast();
    }
  }

  Future<Position?> _getPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
  }

  WeatherData _fallbackCurrent(String reason) {
    return WeatherData(temp: 31, humidity: 65, rainProb: 0.12, condition: 'Sunny');
  }

  List<WeatherForecast> _fallbackForecast() {
    return List.generate(5, (i) => WeatherForecast(
      date: DateTime.now().add(Duration(days: i)),
      temp: 30 + i.toDouble(),
      condition: 'Clear',
      rainProb: 0.1,
    ));
  }
}

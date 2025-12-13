import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../utils/constants.dart';

class WeatherService {
  Future<WeatherData> getWeather(String city) async {
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric&lang=ru'
    );
    
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      return WeatherData(
        city: data['name'],
        temperature: data['main']['temp'].toDouble(),
        humidity: data['main']['humidity'].toDouble(),
        description: data['weather'][0]['description'],
        timestamp: DateTime.now(),
      );
    } else {
      throw Exception('Ошибка загрузки погоды для города: $city');
    }
  }
  
  double calculateHeatIndex(double temperature, double humidity) {
    if (temperature < 20) {
      return temperature; 
    }
    
    final h = humidity.clamp(0.0, 100.0);
    final t = temperature;
    
    const c1 = -8.78469475556;
    const c2 = 1.61139411;
    const c3 = 2.33854883889;
    const c4 = -0.14611605;
    const c5 = -0.012308094;
    const c6 = -0.0164248277778;
    const c7 = 0.002211732;
    const c8 = 0.00072546;
    const c9 = -0.000003582;
    
    final hi = c1 +
        c2 * t +
        c3 * h +
        c4 * t * h +
        c5 * t * t +
        c6 * h * h +
        c7 * t * t * h +
        c8 * t * h * h +
        c9 * t * t * h * h;
    
    return double.parse(hi.toStringAsFixed(1));
  }
  
  String getHeatIndexDescription(double heatIndex) {
    if (heatIndex < 27) return 'Нормально';
    if (heatIndex < 32) return 'Внимание: возможно тепловое истощение';
    if (heatIndex < 41) return 'Опасность: весьма вероятно тепловое истощение';
    if (heatIndex < 54) return 'Высокая опасность: вероятен тепловой удар';
    return 'Чрезвычайная опасность: тепловой удар неизбежен';
  }
}
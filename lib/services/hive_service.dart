import 'package:hive/hive.dart';
import '../models/weather_model.dart';
import '../models/calculation_model.dart';

class HiveService {
  final Box<WeatherData> weatherBox;
  final Box<CalculationData> calculationBox;
  
  HiveService()
      : weatherBox = Hive.box<WeatherData>('weather_history'),
        calculationBox = Hive.box<CalculationData>('calculation_history');
  
  // Погода
  void saveWeather(WeatherData weather) {
    final key = '${weather.city}_${weather.timestamp.millisecondsSinceEpoch}';
    weatherBox.put(key, weather);
  }
  
  List<WeatherData> getWeatherHistory() {
    return weatherBox.values.toList().reversed.toList();
  }
  
  void clearWeatherHistory() {
    weatherBox.clear();
  }
  
  // Расчеты
  void saveCalculation(CalculationData calculation) {
    final key = 'calc_${calculation.timestamp.millisecondsSinceEpoch}';
    calculationBox.put(key, calculation);
  }
  
  List<CalculationData> getCalculationHistory() {
    return calculationBox.values.toList().reversed.toList();
  }
  
  void clearCalculationHistory() {
    calculationBox.clear();
  }
}
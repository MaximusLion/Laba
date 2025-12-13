import 'package:hive/hive.dart';

part 'calculation_model.g.dart';

@HiveType(typeId: 1)
class CalculationData {
  @HiveField(0)
  final double temperature;
  
  @HiveField(1)
  final double humidity;
  
  @HiveField(2)
  final double heatIndex;
  
  @HiveField(3)
  final String resultDescription;
  
  @HiveField(4)
  final DateTime timestamp;
  
  CalculationData({
    required this.temperature,
    required this.humidity,
    required this.heatIndex,
    required this.resultDescription,
    required this.timestamp,
  });
}
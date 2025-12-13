import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../services/hive_service.dart';
import '../models/calculation_model.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _humidityController = TextEditingController();
  final WeatherService _weatherService = WeatherService();
  final HiveService _hiveService = HiveService();
  CalculationData? _lastCalculation;
  String _result = '';
  List<CalculationData> _calculationHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _calculationHistory = _hiveService.getCalculationHistory();
    });
  }

  void _calculateHeatIndex() {
    final temp = double.tryParse(_tempController.text);
    final humidity = double.tryParse(_humidityController.text);

    if (temp == null || humidity == null) {
      setState(() {
        _result = 'Введите корректные числа';
      });
      return;
    }
    
    if (temp < -50 || temp > 50) {
      setState(() {
        _result = 'Температура должна быть от -50°C до 50°C';
      });
      return;
    }
    
    if (humidity < 0 || humidity > 100) {
      setState(() {
        _result = 'Влажность должна быть от 0% до 100%';
      });
      return;
    }

    final heatIndex = _weatherService.calculateHeatIndex(temp, humidity);
    final description = _weatherService.getHeatIndexDescription(heatIndex);

    final calculation = CalculationData(
      temperature: temp,
      humidity: humidity,
      heatIndex: heatIndex,
      resultDescription: description,
      timestamp: DateTime.now(),
    );

    setState(() {
      _lastCalculation = calculation;
      _result = 'Температура: ${temp}°C\n'
                'Влажность: ${humidity}%\n'
                'Индекс жары: $heatIndex°C\n'
                '$description';
    });

    _hiveService.saveCalculation(calculation);
    _loadHistory();
  }

  void _clearFields() {
    _tempController.clear();
    _humidityController.clear();
    setState(() {
      _result = '';
      _lastCalculation = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Расчет индекса жары')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Форма ввода
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _tempController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Температура (°C)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.thermostat),
                        hintText: 'от -50 до 50',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _humidityController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Влажность (%)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.water_drop),
                        hintText: 'от 0 до 100',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: _calculateHeatIndex,
                          child: const Text('Рассчитать'),
                        ),
                        OutlinedButton(
                          onPressed: _clearFields,
                          child: const Text('Очистить'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            if (_result.isNotEmpty)
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Результат расчета',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _result,
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      if (_lastCalculation != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Рассчитано: ${_lastCalculation!.timestamp.toString().substring(0, 16)}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 10),
            
            const Row(
              children: [
                Icon(Icons.history, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'История расчетов',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            
            // История расчетов
            Expanded(
              child: _calculationHistory.isEmpty
                  ? const Center(
                      child: Text('История расчетов пуста'),
                    )
                  : ListView.builder(
                      itemCount: _calculationHistory.length,
                      itemBuilder: (context, index) {
                        final calc = _calculationHistory[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.calculate, color: Colors.blue),
                            title: Text('${calc.temperature}°C / ${calc.humidity}%'),
                            subtitle: Text('Индекс жары: ${calc.heatIndex}°C'),
                            trailing: Text(calc.timestamp.toString().substring(11, 16)),
                            onTap: () {
                              setState(() {
                                _tempController.text = calc.temperature.toString();
                                _humidityController.text = calc.humidity.toString();
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
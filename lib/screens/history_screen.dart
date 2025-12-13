import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HiveService _hiveService = HiveService();
  List<dynamic> _weatherHistory = [];
  List<dynamic> _calculationHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    setState(() {
      _weatherHistory = _hiveService.getWeatherHistory();
      _calculationHistory = _hiveService.getCalculationHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('История'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Погода', icon: Icon(Icons.cloud)),
              Tab(text: 'Расчеты', icon: Icon(Icons.calculate)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // История погоды
            _weatherHistory.isEmpty
                ? const Center(
                    child: Text('История запросов погоды пуста'),
                  )
                : ListView.builder(
                    itemCount: _weatherHistory.length,
                    itemBuilder: (context, index) {
                      final weather = _weatherHistory[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: const Icon(Icons.location_city, color: Colors.blue),
                          title: Text(weather.city),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Температура: ${weather.temperature}°C'),
                              Text('Влажность: ${weather.humidity}%'),
                              Text(weather.description),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(weather.timestamp.toString().substring(11, 16)),
                              Text(weather.timestamp.toString().substring(0, 10)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
            
            // История расчетов
            _calculationHistory.isEmpty
                ? const Center(
                    child: Text('История расчетов пуста'),
                  )
                : ListView.builder(
                    itemCount: _calculationHistory.length,
                    itemBuilder: (context, index) {
                      final calc = _calculationHistory[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: const Icon(Icons.calculate, color: Colors.green),
                          title: Text('Индекс жары: ${calc.heatIndex}°C'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Температура: ${calc.temperature}°C'),
                              Text('Влажность: ${calc.humidity}%'),
                              Text(calc.resultDescription),
                            ],
                          ),
                          trailing: Text(calc.timestamp.toString().substring(11, 16)),
                        ),
                      );
                    },
                  ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            _hiveService.clearWeatherHistory();
            _hiveService.clearCalculationHistory();
            setState(() {
              _weatherHistory = [];
              _calculationHistory = [];
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Вся история очищена'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: const Icon(Icons.delete),
          tooltip: 'Очистить всю историю',
        ),
      ),
    );
  }
}
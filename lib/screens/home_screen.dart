import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../services/hive_service.dart';
import 'developer_screen.dart';
import 'calculator_screen.dart';
import 'history_screen.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _cityController = TextEditingController(text: 'Москва');
  final WeatherService _weatherService = WeatherService();
  final HiveService _hiveService = HiveService();
  WeatherData? _currentWeather;
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final weather = await _weatherService.getWeather(_cityController.text);
      setState(() {
        _currentWeather = weather;
      });
      _hiveService.saveWeather(weather);
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _openWeatherWebsite() async {
    const url = 'https://pkg-edu.ru/news/okhrana-truda-pri-povyshennykh-temperaturakh/';
    final uri = Uri.parse(url);
    
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication, 
        );
      } else {
        _showUrlError(context);
      }
    } catch (e) {
      _showUrlError(context);
    }
  }

  void _showUrlError(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Не удалось открыть ссылку'),
        content: const Text('Ссылка: https://pkg-edu.ru/news/okhrana-truda-pri-povyshennykh-temperaturakh/\n\n'
            'Скопируйте ссылку и откройте в браузере вручную.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ОК'),
          ),
          TextButton(
            onPressed: () {
              // Копирование ссылки в буфер обмена
              Clipboard.setData(const ClipboardData(
                text: 'https://pkg-edu.ru/news/okhrana-truda-pri-povyshennykh-temperaturakh/',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ссылка скопирована в буфер обмена'),
                  duration: Duration(seconds: 2),
                ),
              );
              Navigator.pop(context);
            },
            child: const Text('Копировать ссылку'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода и индекс жары'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DeveloperScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'Город',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _loadWeather,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Загрузить'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            if (_error.isNotEmpty)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(_error, style: const TextStyle(color: Colors.red)),
                ),
              ),
            
            if (_currentWeather != null) ...[
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        _currentWeather!.city,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${_currentWeather!.temperature}°C',
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      Text(_currentWeather!.description),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildWeatherInfo('Влажность', '${_currentWeather!.humidity}%'),
                          _buildWeatherInfo('Время', _currentWeather!.timestamp.toString().substring(11, 16)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Расчет индекса жары
                      FutureBuilder(
                        future: Future.microtask(() {
                          final hi = _weatherService.calculateHeatIndex(
                            _currentWeather!.temperature,
                            _currentWeather!.humidity,
                          );
                          return hi;
                        }),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            final hi = snapshot.data!;
                            final desc = _weatherService.getHeatIndexDescription(hi);
                            return Card(
                              color: _getHeatIndexColor(hi),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    const Text('Индекс жары', style: TextStyle(fontWeight: FontWeight.bold)),
                                    Text('$hi°C', style: const TextStyle(fontSize: 24)),
                                    Text(desc, textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            );
                          }
                          return const CircularProgressIndicator();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              // Ссылка на рекомендации
              Card(
                child: ListTile(
                  leading: const Icon(Icons.open_in_browser),
                  title: const Text('Открыть рекомендации по жаре'),
                  subtitle: const Text('Сайт ПрофКадрыГрупп'),
                  onTap: _openWeatherWebsite,
                ),
              ),
            ],
            
            const Spacer(),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.calculate),
                  label: const Text('Расчет индекса'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CalculatorScreen()),
                    );
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.person),
                  label: const Text('Разработчик'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const DeveloperScreen()),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(String title, String value) {
    return Column(
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Color _getHeatIndexColor(double heatIndex) {
    if (heatIndex < 27) return Colors.green[100]!;
    if (heatIndex < 32) return Colors.yellow[100]!;
    if (heatIndex < 41) return Colors.orange[100]!;
    if (heatIndex < 54) return Colors.red[100]!;
    return Colors.purple[100]!;
  }
}
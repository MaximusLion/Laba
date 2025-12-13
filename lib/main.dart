import 'package:flutter/material.dart';
<<<<<<< Updated upstream
=======
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';
import 'models/weather_model.dart';
import 'models/calculation_model.dart';
>>>>>>> Stashed changes

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(WeatherDataAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(CalculationDataAdapter());
  }
  
  await Hive.openBox<WeatherData>('weather_history');
  await Hive.openBox<CalculationData>('calculation_history');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
<<<<<<< Updated upstream
      home: Scaffold(
        appBar: AppBar(
          
          title: Text('Легендарные моменты из легендарного мультфильма',
          style: TextStyle(
            fontSize: 30.0, 
          ),
          ),
          centerTitle: true,
        ),
        body: MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child:SingleChildScrollView(
        
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 134, 108, 108),
            child: Image.asset(
              'logo_1.jpg', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 134, 108, 108),
            child: Image.asset(
              'logo_2.jpg', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: Color.fromARGB(255, 42, 23, 146),
            child: Image.asset(
              'logo_3.jpg', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 42, 23, 146),
            child: Image.asset(
              'logo_4.jpg',
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 42, 23, 146),
            child: Image.asset(
              'logo_5.jpg', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 175, 14, 14),
            child: Image.asset(
              'logo_6.png', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
          Container(
            padding: EdgeInsets.all(8.0),
            color: const Color.fromARGB(255, 175, 14, 14),
            child: Image.asset(
              'logo_7.jpg', 
              height: 500,
              width: 750,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      )
=======
      title: 'Погода и индекс жары',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
>>>>>>> Stashed changes
    );
  }
}
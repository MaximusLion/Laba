import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'screens/equation_cubit.dart';
import 'screens/equation_screen.dart';
import 'screens/history_cubit.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор квадратных уравнений',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: BlocProvider(
        create: (context) => EquationCubit(),
        child: const EquationScreen(),
      ),
      onGenerateRoute: (settings) {
        if (settings.name == '/history') {
          return MaterialPageRoute(
            builder: (context) => BlocProvider(
              create: (context) => HistoryCubit(),
              child: const HistoryScreen(),
            ),
          );
        }
        return null;
      },
    );
  }
}
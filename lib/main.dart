import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(MyApp());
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
      home: const QuadraticEquationInputScreen(),
    );
  }
}

class QuadraticEquationInputScreen extends StatefulWidget {
  const QuadraticEquationInputScreen({super.key});

  @override
  State<QuadraticEquationInputScreen> createState() => _QuadraticEquationInputScreenState();
}

class _QuadraticEquationInputScreenState extends State<QuadraticEquationInputScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController aController = TextEditingController();
  final TextEditingController bController = TextEditingController();
  final TextEditingController cController = TextEditingController();
  bool isAgreed = false;

  void _navigateToResults(BuildContext context) {
    if (_formKey.currentState!.validate() && isAgreed) {
      final double a = double.parse(aController.text);
      final double b = double.parse(bController.text);
      final double c = double.parse(cController.text);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            a: a,
            b: b,
            c: c,
          ),
        ),
      );
    } else if (!isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Необходимо согласие на обработку данных'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Павленко Максим Константинович'), 
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Калькулятор квадратных уравнений',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text(
                'Введите коэффициенты уравнения:',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 10),
              Text(
                'ax² + bx + c = 0',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 20),
              
              // Поле для коэффициента a
              TextFormField(
                controller: aController,
                decoration: const InputDecoration(
                  labelText: 'Коэффициент a',
                  border: OutlineInputBorder(),
                  hintText: 'Введите число',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Поле не может быть пустым';
                  }
                  final double? number = double.tryParse(value);
                  if (number == null) {
                    return 'Введите корректное число';
                  }
                  if (number == 0) {
                    return 'Коэффициент a не может быть равен 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              
              // Поле для коэффициента b
              TextFormField(
                controller: bController,
                decoration: const InputDecoration(
                  labelText: 'Коэффициент b',
                  border: OutlineInputBorder(),
                  hintText: 'Введите число',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Поле не может быть пустым';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Введите корректное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              
              // Поле для коэффициента c
              TextFormField(
                controller: cController,
                decoration: const InputDecoration(
                  labelText: 'Коэффициент c',
                  border: OutlineInputBorder(),
                  hintText: 'Введите число',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Поле не может быть пустым';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Введите корректное число';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              
              // Чекбокс согласия
              CheckboxListTile(
                title: const Text('Я согласен на обработку персональных данных'),
                value: isAgreed,
                onChanged: (bool? value) {
                  setState(() {
                    isAgreed = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 30),
              
              // Кнопка расчета
              Center(
                child: ElevatedButton(
                  onPressed: () => _navigateToResults(context),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  child: const Text('Рассчитать корни'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResultsScreen extends StatelessWidget {
  final double a;
  final double b;
  final double c;

  const ResultsScreen({
    super.key,
    required this.a,
    required this.b,
    required this.c,
  });

  @override
  Widget build(BuildContext context) {
    final equationResults = _calculateQuadraticEquation(a, b, c);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Результаты расчета'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Результаты решения квадратного уравнения:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Уравнение: ${a}x² ${b >= 0 ? '+' : ''}${b}x ${c >= 0 ? '+' : ''}$c = 0',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            Text(
              'Дискриминант: D = ${equationResults['discriminant'].toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text(
              equationResults['result'],
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            if (equationResults['x1'] != null)
              Text(
                'x₁ = ${equationResults['x1']!.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 16),
              ),
            if (equationResults['x2'] != null)
              Text(
                'x₂ = ${equationResults['x2']!.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 16),
              ),
            const Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Вернуться назад'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _calculateQuadraticEquation(double a, double b, double c) {
    final discriminant = b * b - 4 * a * c;
    
    if (discriminant > 0) {
      final x1 = (-b + sqrt(discriminant)) / (2 * a);
      final x2 = (-b - sqrt(discriminant)) / (2 * a);
      return {
        'discriminant': discriminant,
        'result': 'Уравнение имеет два действительных корня:',
        'x1': x1,
        'x2': x2,
      };
    } else if (discriminant == 0) {
      final x = -b / (2 * a);
      return {
        'discriminant': discriminant,
        'result': 'Уравнение имеет один действительный корень:',
        'x1': x,
        'x2': null,
      };
    } else {
      return {
        'discriminant': discriminant,
        'result': 'Уравнение не имеет действительных корней',
        'x1': null,
        'x2': null,
      };
    }
  }
}
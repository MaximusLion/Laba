import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'equation_cubit.dart';
import 'equation_state.dart';
import 'history_screen.dart'; 
import 'history_cubit.dart';

class EquationScreen extends StatefulWidget {
  const EquationScreen({super.key});

  @override
  State<EquationScreen> createState() => _EquationScreenState();
}

class _EquationScreenState extends State<EquationScreen> {
  final TextEditingController _aController = TextEditingController();
  final TextEditingController _bController = TextEditingController();
  final TextEditingController _cController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EquationCubit>().initializeInput();
    });
  }

  @override
  void dispose() {
    _aController.dispose();
    _bController.dispose();
    _cController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Павленко Максим Константинович'),
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: const Icon(Icons.history),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => BlocProvider(
                  create: (context) => HistoryCubit(),
                  child: const HistoryScreen(),
                ),
              ),
            );
          },
        ),
      ),
      body: BlocListener<EquationCubit, EquationState>(
        listener: (context, state) {
          // Обновляем контроллеры когда состояние меняется
          if (state is EquationInputState) {
            _updateControllers(state);
          }
        },
        child: BlocBuilder<EquationCubit, EquationState>(
          builder: (context, state) {
            // Обработка различных состояний
            if (state is EquationInitial) {
              return _buildLoading();
            } else if (state is EquationInputState) {
              return _buildInputScreen(context, state);
            } else if (state is EquationLoadingState) {
              return _buildLoading();
            } else if (state is EquationResultState) {
              return _buildResultScreen(context, state);
            } else if (state is EquationErrorState) {
              return _buildErrorScreen(context, state);
            } else {
              return _buildLoading();
            }
          },
        ),
      ),
    );
  }

  // Обновление контроллеров 
  void _updateControllers(EquationInputState state) {
    if (_aController.text != state.a.toString()) {
      _aController.text = state.a.toString();
    }
    if (_bController.text != state.b.toString()) {
      _bController.text = state.b.toString();
    }
    if (_cController.text != state.c.toString()) {
      _cController.text = state.c.toString();
    }
  }

  // Экран ввода данных
  Widget _buildInputScreen(BuildContext context, EquationInputState state) {
    final cubit = context.read<EquationCubit>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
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
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 20),
          
          // Поле для коэффициента a
          TextFormField(
            controller: _aController,
            decoration: const InputDecoration(
              labelText: 'Коэффициент a',
              border: OutlineInputBorder(),
              hintText: 'Введите число',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              final a = double.tryParse(value) ?? 1.0;
              cubit.updateCoefficients(
                a, 
                double.tryParse(_bController.text) ?? 0.0, 
                double.tryParse(_cController.text) ?? 0.0,
                state.isAgreed,
              );
            },
          ),
          const SizedBox(height: 15),
          
          // Поле для коэффициента b
          TextFormField(
            controller: _bController,
            decoration: const InputDecoration(
              labelText: 'Коэффициент b',
              border: OutlineInputBorder(),
              hintText: 'Введите число',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              cubit.updateCoefficients(
                double.tryParse(_aController.text) ?? 1.0,
                double.tryParse(value) ?? 0.0,
                double.tryParse(_cController.text) ?? 0.0,
                state.isAgreed,
              );
            },
          ),
          const SizedBox(height: 15),
          
          // Поле для коэффициента c
          TextFormField(
            controller: _cController,
            decoration: const InputDecoration(
              labelText: 'Коэффициент c',
              border: OutlineInputBorder(),
              hintText: 'Введите число',
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (value) {
              cubit.updateCoefficients(
                double.tryParse(_aController.text) ?? 1.0,
                double.tryParse(_bController.text) ?? 0.0,
                double.tryParse(value) ?? 0.0,
                state.isAgreed,
              );
            },
          ),
          const SizedBox(height: 20),
          
          // Чекбокс согласия
          CheckboxListTile(
            title: const Text('Я согласен на обработку персональных данных'),
            value: state.isAgreed,
            onChanged: (bool? value) {
              cubit.updateAgreement(value ?? false);
            },
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 30),
          
          // Кнопка расчета
          Center(
            child: ElevatedButton(
              onPressed: state.isAgreed ? () => cubit.calculateEquation() : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Рассчитать корни'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Экран результатов
  Widget _buildResultScreen(BuildContext context, EquationResultState state) {
    final cubit = context.read<EquationCubit>();

    return SingleChildScrollView(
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
            'Уравнение: ${state.a}x² ${state.b >= 0 ? '+' : ''}${state.b}x ${state.c >= 0 ? '+' : ''}${state.c} = 0',
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 15),
          Text(
            'Дискриминант: D = ${state.discriminant.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Text(
            state.resultMessage,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 30),
          if (state.x1 != null)
            Text(
              'x₁ = ${state.x1!.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16),
            ),
          if (state.x2 != null) ...[
            const SizedBox(height: 8),
            Text(
              'x₂ = ${state.x2!.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 16),
            ),
          ],
          const SizedBox(height: 40),
          Center(
            child: ElevatedButton(
              onPressed: () => cubit.returnToInput(),
              child: const Text('Вернуться к вводу'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Экран ошибки
  Widget _buildErrorScreen(BuildContext context, EquationErrorState state) {
    final cubit = context.read<EquationCubit>();

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 20),
              Text(
                state.errorMessage,
                style: const TextStyle(fontSize: 18, color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => cubit.initializeInput(),
                child: const Text('Вернуться к вводу'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Индикатор загрузки
  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('Выполняются расчеты...'),
        ],
      ),
    );
  }
}
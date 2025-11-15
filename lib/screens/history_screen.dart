import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'history_cubit.dart';
import '../models/equation_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Загружаем уравнения при инициализации экрана
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryCubit>().loadEquations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История расчетов'),
        backgroundColor: Colors.green,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocConsumer<HistoryCubit, HistoryState>(
        listener: (context, state) {
          if (state is HistoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is HistoryInitial || state is HistoryLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HistoryError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<HistoryCubit>().loadEquations(),
                      child: const Text('Повторить'),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is HistoryLoaded) {
            final equations = state.equations;
            
            if (equations.isEmpty) {
              return const Center(
                child: Text(
                  'Нет сохраненных расчетов',
                  style: TextStyle(fontSize: 18),
                ),
              );
            }
            
            return ListView.builder(
              itemCount: equations.length,
              itemBuilder: (context, index) {
                final equation = equations[index];
                return _buildEquationCard(context, equation);
              },
            );
          }
          
          return const Center(child: Text('Неизвестное состояние'));
        },
      ),
      floatingActionButton: BlocBuilder<HistoryCubit, HistoryState>(
        builder: (context, state) {
          if (state is HistoryLoaded && state.equations.isNotEmpty) {
            return FloatingActionButton(
              onPressed: () => context.read<HistoryCubit>().refresh(),
              child: const Icon(Icons.refresh),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEquationCard(BuildContext context, EquationModel equation) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${equation.a}x² ${equation.b >= 0 ? '+' : ''}${equation.b}x ${equation.c >= 0 ? '+' : ''}${equation.c} = 0',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteDialog(context, equation),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Дискриминант: D = ${equation.discriminant.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              equation.resultMessage,
              style: const TextStyle(fontSize: 14),
            ),
            if (equation.x1 != null) ...[
              const SizedBox(height: 4),
              Text(
                'x₁ = ${equation.x1!.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
            if (equation.x2 != null) ...[
              const SizedBox(height: 4),
              Text(
                'x₂ = ${equation.x2!.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Рассчитано: ${_formatDate(equation.createdAt)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showDeleteDialog(BuildContext context, EquationModel equation) {
    // Сохраняем ссылку на cubit до открытия диалога
    final historyCubit = context.read<HistoryCubit>();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Удалить запись?'),
          content: Text(
              'Вы уверены, что хотите удалить расчет уравнения ${equation.a}x² ${equation.b >= 0 ? '+' : ''}${equation.b}x ${equation.c >= 0 ? '+' : ''}${equation.c} = 0?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            TextButton(
              onPressed: () {
                // Используем сохраненную ссылку на cubit
                historyCubit.deleteEquation(equation.id);
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Запись удалена'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
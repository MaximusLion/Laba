import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/storage_service.dart';
import '../models/equation_model.dart';

abstract class HistoryState {}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final List<EquationModel> equations;
  
  HistoryLoaded(this.equations);
}

class HistoryError extends HistoryState {
  final String message;
  
  HistoryError(this.message);
}

class HistoryCubit extends Cubit<HistoryState> {
  final StorageService _storageService = StorageService();

  HistoryCubit() : super(HistoryInitial());

  // Загрузка всех сохраненных уравнений
  void loadEquations() async {
    emit(HistoryLoading());
    
    try {
      final equations = await _storageService.getEquations();
      emit(HistoryLoaded(equations));
    } catch (e) {
      emit(HistoryError('Ошибка загрузки данных: $e'));
    }
  }

  // Удаление уравнения
  void deleteEquation(int id) async {
    final currentState = state;
    try {
      await _storageService.deleteEquation(id);
      // Перезагружаем список после удаления
      if (currentState is HistoryLoaded) {
        final updatedEquations = currentState.equations.where((eq) => eq.id != id).toList();
        emit(HistoryLoaded(updatedEquations));
      } else {
        loadEquations();
      }
    } catch (e) {
      emit(HistoryError('Ошибка удаления: $e'));
    }
  }

  // Обновление списка
  void refresh() {
    loadEquations();
  }
}
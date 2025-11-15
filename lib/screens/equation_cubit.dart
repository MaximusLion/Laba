import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math';
import 'equation_state.dart';
import '../services/storage_service.dart';
import '../services/shared_preferences_service.dart';
import '../models/equation_model.dart';

class EquationCubit extends Cubit<EquationState> {
  final StorageService _storageService = StorageService();
  final SharedPreferencesService _prefsService = SharedPreferencesService();

  EquationCubit() : super(const EquationInitial());

  // Инициализация состояния ввода с загрузкой из SharedPreferences
  void initializeInput() async {
    try {
      final lastCoefficients = await _prefsService.getLastCoefficients();
      final userAgreement = await _prefsService.getUserAgreement();
      
      emit(EquationInputState(
        a: lastCoefficients['a']!,
        b: lastCoefficients['b']!,
        c: lastCoefficients['c']!,
        isAgreed: userAgreement,
      ));
    } catch (e) {
      emit(const EquationInputState(
        a: 1.0,
        b: 0.0,
        c: 0.0,
        isAgreed: false,
      ));
    }
  }

  // Rоэффициентов с сохранением в SharedPreferences
  void updateCoefficients(double a, double b, double c, bool isAgreed) async {
    emit(EquationInputState(
      a: a,
      b: b,
      c: c,
      isAgreed: isAgreed,
    ));
    
    // Сохраняем в SharedPreferences
    await _prefsService.saveLastCoefficients(a, b, c);
  }

  // Cогласиt с сохранением в SharedPreferences
  void updateAgreement(bool isAgreed) async {
    if (state is EquationInputState) {
      final currentState = state as EquationInputState;
      emit(EquationInputState(
        a: currentState.a,
        b: currentState.b,
        c: currentState.c,
        isAgreed: isAgreed,
      ));
      
      // Сохраняем в SharedPreferences
      await _prefsService.saveUserAgreement(isAgreed);
    }
  }

  // Расчет уравнения с сохранением в хранилище
  void calculateEquation() async {
    if (state is! EquationInputState) return;
    
    final inputState = state as EquationInputState;
    
    // Валидация
    if (!inputState.isAgreed) {
      emit(EquationErrorState('Необходимо согласие на обработку данных'));
      return;
    }
    
    if (inputState.a == 0) {
      emit(EquationErrorState('Коэффициент a не может быть равен 0'));
      return;
    }
    
    emit(const EquationLoadingState());
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    final result = _performCalculation(inputState.a, inputState.b, inputState.c);
    
    // Сохраняем результат в хранилище
    try {
      await _storageService.saveEquation(EquationModel(
        id: DateTime.now().millisecondsSinceEpoch,
        a: inputState.a,
        b: inputState.b,
        c: inputState.c,
        discriminant: result['discriminant'] as double, 
        resultMessage: result['resultMessage'] as String,
        x1: result['x1'] as double?, 
        x2: result['x2'] as double?,
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      print('Ошибка сохранения уравнения: $e');
    }
    
    emit(EquationResultState(
      a: inputState.a,
      b: inputState.b,
      c: inputState.c,
      discriminant: result['discriminant'] as double,
      resultMessage: result['resultMessage'] as String,
      x1: result['x1'] as double?,
      x2: result['x2'] as double?,
    ));
  }

  // Возврат к вводу
  void returnToInput() {
    if (state is EquationResultState) {
      final resultState = state as EquationResultState;
      emit(EquationInputState(
        a: resultState.a,
        b: resultState.b,
        c: resultState.c,
        isAgreed: true,
      ));
    }
  }

  // Получение всех сохраненных уравнений
  Future<List<EquationModel>> getSavedEquations() async {
    return await _storageService.getEquations();
  }

  // Удаление уравнения по ID
  Future<void> deleteEquation(int id) async {
    await _storageService.deleteEquation(id);
  }

  // Выполнение расчетов
  Map<String, dynamic> _performCalculation(double a, double b, double c) {
    final discriminant = b * b - 4 * a * c;
    
    if (discriminant > 0) {
      final x1 = (-b + sqrt(discriminant)) / (2 * a);
      final x2 = (-b - sqrt(discriminant)) / (2 * a);
      return {
        'discriminant': discriminant,
        'resultMessage': 'Уравнение имеет два действительных корня:',
        'x1': x1,
        'x2': x2,
      };
    } else if (discriminant == 0) {
      final x = -b / (2 * a);
      return {
        'discriminant': discriminant,
        'resultMessage': 'Уравнение имеет один действительный корень:',
        'x1': x,
        'x2': null,
      };
    } else {
      return {
        'discriminant': discriminant,
        'resultMessage': 'Уравнение не имеет действительных корней',
        'x1': null,
        'x2': null,
      };
    }
  }
}
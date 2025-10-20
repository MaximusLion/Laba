import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math';

import 'equation_state.dart';

class EquationCubit extends Cubit<EquationState> {
  EquationCubit() : super(const EquationInitial());

  // Инициализация состояния ввода
  void initializeInput() {
    emit(const EquationInputState(
      a: 1.0,
      b: 0.0,
      c: 0.0,
      isAgreed: false,
    ));
  }

  // Обновление коэффициентов
  void updateCoefficients(double a, double b, double c, bool isAgreed) {
    emit(EquationInputState(
      a: a,
      b: b,
      c: c,
      isAgreed: isAgreed,
    ));
  }

  // Обновление согласия
  void updateAgreement(bool isAgreed) {
    if (state is EquationInputState) {
      final currentState = state as EquationInputState;
      emit(EquationInputState(
        a: currentState.a,
        b: currentState.b,
        c: currentState.c,
        isAgreed: isAgreed,
      ));
    }
  }

  // Расчет уравнения
  void calculateEquation() {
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
    
    // Имитация загрузки (для демонстрации состояний)
    Future.delayed(const Duration(milliseconds: 500), () {
      _performCalculation(inputState.a, inputState.b, inputState.c);
    });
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

  // Выполнение расчетов
  void _performCalculation(double a, double b, double c) {
    final discriminant = b * b - 4 * a * c;
    
    if (discriminant > 0) {
      final x1 = (-b + sqrt(discriminant)) / (2 * a);
      final x2 = (-b - sqrt(discriminant)) / (2 * a);
      emit(EquationResultState(
        a: a,
        b: b,
        c: c,
        discriminant: discriminant,
        resultMessage: 'Уравнение имеет два действительных корня:',
        x1: x1,
        x2: x2,
      ));
    } else if (discriminant == 0) {
      final x = -b / (2 * a);
      emit(EquationResultState(
        a: a,
        b: b,
        c: c,
        discriminant: discriminant,
        resultMessage: 'Уравнение имеет один действительный корень:',
        x1: x,
        x2: null,
      ));
    } else {
      emit(EquationResultState(
        a: a,
        b: b,
        c: c,
        discriminant: discriminant,
        resultMessage: 'Уравнение не имеет действительных корней',
        x1: null,
        x2: null,
      ));
    }
  }
}
import 'package:flutter/foundation.dart';


@immutable
abstract class EquationState {
  const EquationState();
}

class EquationInitial extends EquationState {
  const EquationInitial();
}

class EquationInputState extends EquationState {
  final double a;
  final double b;
  final double c;
  final bool isAgreed;
  
  const EquationInputState({
    required this.a,
    required this.b,
    required this.c,
    required this.isAgreed,
  });
}

class EquationLoadingState extends EquationState {
  const EquationLoadingState();
}

class EquationResultState extends EquationState {
  final double a;
  final double b;
  final double c;
  final double discriminant;
  final String resultMessage;
  final double? x1;
  final double? x2;
  
  const EquationResultState({
    required this.a,
    required this.b,
    required this.c,
    required this.discriminant,
    required this.resultMessage,
    this.x1,
    this.x2,
  });
}

class EquationErrorState extends EquationState {
  final String errorMessage;
  
  const EquationErrorState(this.errorMessage);
}
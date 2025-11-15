import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/equation_model.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final List<EquationModel> _memoryStorage = [];
  static const String _equationsKey = 'saved_equations';

  // Сохранение уравнения
  Future<int> saveEquation(EquationModel equation) async {
    if (kIsWeb) {
      // Для Web - храним в памяти
      return _saveToMemory(equation);
    } else {
      // Для мобильных - храним в SharedPreferences
      return await _saveToSharedPreferences(equation);
    }
  }

  // Получение всех уравнений
  Future<List<EquationModel>> getEquations() async {
    if (kIsWeb) {
      return _getFromMemory();
    } else {
      return await _getFromSharedPreferences();
    }
  }

  // Удаление уравнения
  Future<void> deleteEquation(int id) async {
    if (kIsWeb) {
      _deleteFromMemory(id);
    } else {
      await _deleteFromSharedPreferences(id);
    }
  }

  // Методы для хранения в памяти (Web)
  int _saveToMemory(EquationModel equation) {
    _memoryStorage.insert(0, equation);
    return equation.id;
  }

  List<EquationModel> _getFromMemory() {
    return List.from(_memoryStorage);
  }

  void _deleteFromMemory(int id) {
    _memoryStorage.removeWhere((equation) => equation.id == id);
  }

  // Методы для хранения в SharedPreferences (Mobile)
  Future<int> _saveToSharedPreferences(EquationModel equation) async {
    final prefs = await SharedPreferences.getInstance();
    final equationsJson = prefs.getStringList(_equationsKey) ?? [];
    
    equationsJson.insert(0, _equationToJson(equation));
    await prefs.setStringList(_equationsKey, equationsJson);
    
    return equation.id;
  }

  Future<List<EquationModel>> _getFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final equationsJson = prefs.getStringList(_equationsKey) ?? [];
    
    final equations = equationsJson
        .map(_equationFromJson)
        .where((equation) => equation != null)
        .cast<EquationModel>()
        .toList();
    
    return equations;
  }

  Future<void> _deleteFromSharedPreferences(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final equationsJson = prefs.getStringList(_equationsKey) ?? [];
    
    final updatedEquations = equationsJson
        .where((json) {
          final equation = _equationFromJson(json);
          return equation?.id != id;
        })
        .toList();
    
    await prefs.setStringList(_equationsKey, updatedEquations);
  }

  // Вспомогательные методы для JSON
  String _equationToJson(EquationModel equation) {
    return '${equation.id}|${equation.a}|${equation.b}|${equation.c}|${equation.discriminant}|${equation.resultMessage}|${equation.x1}|${equation.x2}|${equation.createdAt.millisecondsSinceEpoch}';
  }

  EquationModel? _equationFromJson(String json) {
    try {
      final parts = json.split('|');
      if (parts.length != 9) return null;
      
      return EquationModel(
        id: int.parse(parts[0]),
        a: double.parse(parts[1]),
        b: double.parse(parts[2]),
        c: double.parse(parts[3]),
        discriminant: double.parse(parts[4]),
        resultMessage: parts[5],
        x1: (parts[6] != 'null' && parts[6].isNotEmpty) ? double.tryParse(parts[6]) : null,
        x2: (parts[7] != 'null' && parts[7].isNotEmpty) ? double.tryParse(parts[7]) : null,
        createdAt: DateTime.fromMillisecondsSinceEpoch(int.parse(parts[8])),
      );
    } catch (e) {
      print('Ошибка парсинга уравнения: $e');
      return null;
    }
  }
}
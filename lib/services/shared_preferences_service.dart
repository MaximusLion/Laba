import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static final SharedPreferencesService _instance = SharedPreferencesService._internal();
  factory SharedPreferencesService() => _instance;
  SharedPreferencesService._internal();

  static SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Сохранение последних введенных коэффициентов
  Future<void> saveLastCoefficients(double a, double b, double c) async {
    final preferences = await prefs;
    await preferences.setDouble('last_a', a);
    await preferences.setDouble('last_b', b);
    await preferences.setDouble('last_c', c);
  }

  // Получение последних введенных коэффициентов
  Future<Map<String, double>> getLastCoefficients() async {
    final preferences = await prefs;
    return {
      'a': preferences.getDouble('last_a') ?? 1.0,
      'b': preferences.getDouble('last_b') ?? 0.0,
      'c': preferences.getDouble('last_c') ?? 0.0,
    };
  }

  // Сохранение согласия пользователя
  Future<void> saveUserAgreement(bool isAgreed) async {
    final preferences = await prefs;
    await preferences.setBool('user_agreement', isAgreed);
  }

  // Получение согласия пользователя
  Future<bool> getUserAgreement() async {
    final preferences = await prefs;
    return preferences.getBool('user_agreement') ?? false;
  }

  // Очистка всех данных
  Future<void> clearAllData() async {
    final preferences = await prefs;
    await preferences.clear();
  }
}
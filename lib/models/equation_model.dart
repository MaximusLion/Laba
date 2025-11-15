class EquationModel {
  final int id;
  final double a;
  final double b;
  final double c;
  final double discriminant;
  final String resultMessage;
  final double? x1;
  final double? x2;
  final DateTime createdAt;

  EquationModel({
    required this.id,
    required this.a,
    required this.b,
    required this.c,
    required this.discriminant,
    required this.resultMessage,
    this.x1,
    this.x2,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'a': a,
      'b': b,
      'c': c,
      'discriminant': discriminant,
      'result_message': resultMessage,
      'x1': x1,
      'x2': x2,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory EquationModel.fromMap(Map<String, dynamic> map) {
    return EquationModel(
      id: map['id'] ?? DateTime.now().millisecondsSinceEpoch,
      a: map['a']?.toDouble() ?? 0.0,
      b: map['b']?.toDouble() ?? 0.0,
      c: map['c']?.toDouble() ?? 0.0,
      discriminant: map['discriminant']?.toDouble() ?? 0.0,
      resultMessage: map['result_message'] ?? '',
      x1: map['x1']?.toDouble(),
      x2: map['x2']?.toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] ?? 0),
    );
  }
}
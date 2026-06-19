class IngredientModel {
  final String name;
  final double amount;
  final String unit;

  const IngredientModel({
    required this.name,
    required this.amount,
    required this.unit,
  });

  factory IngredientModel.fromMap(Map<String, dynamic> map) {
    return IngredientModel(
      name: (map['name'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      unit: (map['unit'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'amount': amount, 'unit': unit};
  }

  IngredientModel copyWith({String? name, double? amount, String? unit}) {
    return IngredientModel(
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
    );
  }
}

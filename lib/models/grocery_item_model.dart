class GroceryItemModel {
  final String name;
  final double totalAmount;
  final String unit;
  final bool isChecked;

  const GroceryItemModel({
    required this.name,
    required this.totalAmount,
    required this.unit,
    this.isChecked = false,
  });

  GroceryItemModel copyWith({
    String? name,
    double? totalAmount,
    String? unit,
    bool? isChecked,
  }) {
    return GroceryItemModel(
      name: name ?? this.name,
      totalAmount: totalAmount ?? this.totalAmount,
      unit: unit ?? this.unit,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}
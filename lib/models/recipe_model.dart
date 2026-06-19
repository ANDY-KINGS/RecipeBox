import 'package:cloud_firestore/cloud_firestore.dart';
import 'ingredient_model.dart';

class RecipeModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String category;
  final String createdBy;
  final List<IngredientModel> ingredients;
  final List<String> steps;
  final int prepTime;
  final int cookTime;
  final int servings;
  final DateTime createdAt;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sodium;
  final bool isExotic;
  final double price;
  final int accessCount;

  const RecipeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.createdBy,
    required this.ingredients,
    required this.steps,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.createdAt,
    this.calories = 0.0,
    this.protein = 0.0,
    this.carbs = 0.0,
    this.fat = 0.0,
    this.fiber = 0.0,
    this.sodium = 0.0,
    this.isExotic = false,
    this.price = 0.0,
    this.accessCount = 0,
  });

  factory RecipeModel.fromMap(String id, Map<String, dynamic> map) {
    return RecipeModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Dinner',
      createdBy: (map['createdBy'] as String?) ?? '',
      ingredients: (map['ingredients'] as List<dynamic>?)
              ?.map((e) => IngredientModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      steps: (map['steps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      prepTime: (map['prepTime'] as num?)?.toInt() ?? 0,
      cookTime: (map['cookTime'] as num?)?.toInt() ?? 0,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      calories: (map['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (map['fat'] as num?)?.toDouble() ?? 0.0,
      fiber: (map['fiber'] as num?)?.toDouble() ?? 0.0,
      sodium: (map['sodium'] as num?)?.toDouble() ?? 0.0,
      isExotic: (map['isExotic'] as bool?) ?? false,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      accessCount: (map['accessCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'createdBy': createdBy,
      'ingredients': ingredients.map((e) => e.toMap()).toList(),
      'steps': steps,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'createdAt': Timestamp.fromDate(createdAt),
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sodium': sodium,
      'isExotic': isExotic,
      'price': price,
      'accessCount': accessCount,
    };
  }

  RecipeModel copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    String? category,
    String? createdBy,
    List<IngredientModel>? ingredients,
    List<String>? steps,
    int? prepTime,
    int? cookTime,
    int? servings,
    DateTime? createdAt,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    double? sodium,
    bool? isExotic,
    double? price,
    int? accessCount,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      createdBy: createdBy ?? this.createdBy,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sodium: sodium ?? this.sodium,
      isExotic: isExotic ?? this.isExotic,
      price: price ?? this.price,
      accessCount: accessCount ?? this.accessCount,
    );
  }
}
import 'package:flutter/material.dart';
import '../models/grocery_item_model.dart';
import '../models/meal_plan_model.dart';
import '../models/recipe_model.dart';

class GroceryProvider extends ChangeNotifier {
  List<GroceryItemModel> _groceryItems = [];

  List<GroceryItemModel> get groceryItems => _groceryItems;

  void generateList(MealPlanModel plan, List<RecipeModel> allRecipes) {
    final ingredientMap = <String, GroceryItemModel>{};

    for (final day in plan.days.values) {
      final recipeIds = [
        day.breakfastId,
        day.lunchId,
        day.dinnerId,
      ].whereType<String>().toSet();

      for (final recipeId in recipeIds) {
        final recipe = allRecipes.where((r) => r.id == recipeId).firstOrNull;
        if (recipe != null) {
          for (final ingredient in recipe.ingredients) {
            final key = '${ingredient.name}_${ingredient.unit}';
            if (ingredientMap.containsKey(key)) {
              ingredientMap[key] = GroceryItemModel(
                name: ingredient.name,
                totalAmount:
                    ingredientMap[key]!.totalAmount + ingredient.amount,
                unit: ingredient.unit,
                isChecked: ingredientMap[key]!.isChecked,
              );
            } else {
              ingredientMap[key] = GroceryItemModel(
                name: ingredient.name,
                totalAmount: ingredient.amount,
                unit: ingredient.unit,
              );
            }
          }
        }
      }
    }

    _groceryItems = ingredientMap.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  void toggleItem(int index) {
    if (index >= 0 && index < _groceryItems.length) {
      _groceryItems[index] = _groceryItems[index].copyWith(
        isChecked: !_groceryItems[index].isChecked,
      );
      notifyListeners();
    }
  }

  void clearChecks() {
    _groceryItems = _groceryItems
        .map((i) => i.copyWith(isChecked: false))
        .toList();
    notifyListeners();
  }
}
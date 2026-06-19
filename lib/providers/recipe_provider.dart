import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe_model.dart';

class RecipeProvider extends ChangeNotifier {
  List<RecipeModel> _recipes = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  StreamSubscription? _subscription;

  List<RecipeModel> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  List<RecipeModel> get filteredRecipes {
    var list = List<RecipeModel>.from(_recipes);
    if (_selectedCategory != 'All') {
      list = list.where((r) => r.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      list = list
          .where(
            (r) => r.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    return list;
  }

  void fetchRecipes() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = FirebaseFirestore.instance
        .collection('recipes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _recipes = snapshot.docs
                .map((doc) => RecipeModel.fromMap(doc.id, doc.data()))
                .toList();
            _isLoading = false;
            notifyListeners();
          },
          onError: (error) {
            _isLoading = false;
            notifyListeners();
            debugPrint('Error fetching recipes: $error');
          },
        );
  }

  Future<void> addRecipe(RecipeModel recipe) async {
    try {
      await FirebaseFirestore.instance
          .collection('recipes')
          .doc(recipe.id)
          .set(recipe.toMap());
    } catch (e) {
      debugPrint('Error adding recipe: $e');
      rethrow;
    }
  }

  Future<void> updateRecipe(RecipeModel recipe) async {
    try {
      await FirebaseFirestore.instance
          .collection('recipes')
          .doc(recipe.id)
          .update(recipe.toMap());
    } catch (e) {
      debugPrint('Error updating recipe: $e');
      rethrow;
    }
  }

  Future<void> deleteRecipe(String id) async {
    try {
      await FirebaseFirestore.instance.collection('recipes').doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting recipe: $e');
      rethrow;
    }
  }

  void setCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void searchRecipes(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void getRecipeById(String recipeId) {}
}

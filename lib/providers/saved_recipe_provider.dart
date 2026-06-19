import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SavedRecipeProvider extends ChangeNotifier {
  final List<String> _savedIds = [];

  List<String> get savedIds => List.unmodifiable(_savedIds);
  bool isSaved(String id) => _savedIds.contains(id);

  Future<void> fetchSaved(String userId) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_recipes')
          .get();
      _savedIds.clear();
      _savedIds.addAll(snap.docs.map((d) => d.id));
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching saved recipes: $e');
    }
  }

  Future<void> toggleSave(String userId, String recipeId) async {
    try {
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_recipes')
          .doc(recipeId);

      if (_savedIds.contains(recipeId)) {
        await ref.delete();
        _savedIds.remove(recipeId);
      } else {
        await ref.set({
          'recipeId': recipeId,
          'savedAt': FieldValue.serverTimestamp(),
        });
        _savedIds.add(recipeId);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling save: $e');
    }
  }
}
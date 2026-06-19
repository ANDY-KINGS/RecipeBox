import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'recipe_data.dart';

class RecipeSeeder {
  static Future<void> seedAllOnce() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('recipes')
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) return;

      final batch = FirebaseFirestore.instance.batch();
      for (final recipe in RecipeData.recipes) {
        final docRef =
            FirebaseFirestore.instance.collection('recipes').doc();
        batch.set(docRef, recipe);
      }
      await batch.commit();
      debugPrint('Recipe seeding complete: ${RecipeData.recipes.length} recipes added.');
    } catch (e) {
      debugPrint('Error seeding recipes: $e');
    }
  }

  static Future<void> forceReseed() async {
    try {
      debugPrint('Starting force reseed...');
      // Delete all existing recipes
      final snapshot = await FirebaseFirestore.instance
          .collection('recipes')
          .get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
      debugPrint('Deleted ${snapshot.docs.length} existing recipes');

      // Reseed with new data
      final batch = FirebaseFirestore.instance.batch();
      for (final recipe in RecipeData.recipes) {
        final docRef =
            FirebaseFirestore.instance.collection('recipes').doc();
        batch.set(docRef, recipe);
      }
      await batch.commit();
      debugPrint('Force reseed complete: ${RecipeData.recipes.length} recipes added.');
    } catch (e) {
      debugPrint('Error during force reseed: $e');
    }
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseProvider extends ChangeNotifier {
  final Set<String> _purchasedIds = {};
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  Set<String> get purchasedIds => _purchasedIds;

  bool hasPurchased(String recipeId) => _purchasedIds.contains(recipeId);

  Future<void> fetchPurchases(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('purchases')
          .get();

      _purchasedIds.clear();
      _purchasedIds.addAll(snap.docs.map((d) => d.id));

      _isLoading = false;
      notifyListeners();

      debugPrint('Fetched ${_purchasedIds.length} purchases for user $userId');
    } catch (e) {
      _isLoading = false;
      debugPrint('Error fetching purchases: $e');
      notifyListeners();
    }
  }

  Future<void> recordPurchase({
    required String userId,
    required String recipeId,
    required double amount,
    required String reference,
  }) async {
    try {
      // Record purchase in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('purchases')
          .doc(recipeId)
          .set({
        'recipeId': recipeId,
        'amount': amount,
        'paidAt': FieldValue.serverTimestamp(),
        'reference': reference,
        'status': 'completed',
      });

      // Increment access count on recipe
      await FirebaseFirestore.instance
          .collection('recipes')
          .doc(recipeId)
          .update({'accessCount': FieldValue.increment(1)});

      // Update local state
      _purchasedIds.add(recipeId);
      notifyListeners();

      debugPrint('Purchase recorded: $recipeId by $userId');
    } catch (e) {
      debugPrint('Error recording purchase: $e');
      rethrow;
    }
  }

  void clear() {
    _purchasedIds.clear();
    notifyListeners();
  }
}
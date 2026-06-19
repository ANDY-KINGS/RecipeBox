import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseTransaction {
  final String id;
  final String userId;
  final String recipeId;
  final double amount;
  final String paymentMethod; // 'card' or 'mpesa'
  final String transactionReference;
  final String status; // 'completed', 'pending', 'failed'
  final DateTime purchasedAt;
  final String? paymentId; // Stripe payment ID or M-Pesa receipt
  final String? phoneNumber; // For M-Pesa
  final String? errorMessage; // If failed

  PurchaseTransaction({
    required this.id,
    required this.userId,
    required this.recipeId,
    required this.amount,
    required this.paymentMethod,
    required this.transactionReference,
    required this.status,
    required this.purchasedAt,
    this.paymentId,
    this.phoneNumber,
    this.errorMessage,
  });

  factory PurchaseTransaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PurchaseTransaction(
      id: doc.id,
      userId: data['userId'] ?? '',
      recipeId: data['recipeId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      paymentMethod: data['paymentMethod'] ?? 'unknown',
      transactionReference: data['transactionReference'] ?? '',
      status: data['status'] ?? 'pending',
      purchasedAt: (data['purchasedAt'] as Timestamp).toDate(),
      paymentId: data['paymentId'],
      phoneNumber: data['phoneNumber'],
      errorMessage: data['errorMessage'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'recipeId': recipeId,
    'amount': amount,
    'paymentMethod': paymentMethod,
    'transactionReference': transactionReference,
    'status': status,
    'purchasedAt': FieldValue.serverTimestamp(),
    'paymentId': paymentId,
    'phoneNumber': phoneNumber,
    'errorMessage': errorMessage,
  };

  bool get isPaid => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
}

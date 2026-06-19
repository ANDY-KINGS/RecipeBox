import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:intl/intl.dart';

class PaymentResult {
  final bool success;
  final String reference;
  final String? error;
  const PaymentResult({
    required this.success,
    required this.reference,
    this.error,
  });
}

enum PaymentMethod { card, mpesa }

class PaymentService {
  static Future<void> initialize(String publishableKey) async {
    Stripe.publishableKey = publishableKey;
  }

  /// Process card payment
  static Future<PaymentResult> chargeCard({
    required BuildContext context,
    required String email,
    required double amountKES,
    required String recipeId,
    required String recipeName,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    required String cardholderName,
  }) async {
    try {
      debugPrint('Processing card payment: $amountKES KES for $recipeName');

      // Validate card number (Luhn check)
      if (!_luhnCheck(cardNumber)) {
        return PaymentResult(
          success: false,
          reference: '',
          error: 'Invalid card number. Please check and try again.',
        );
      }

      // Validate expiry (MM/YY format, not expired)
      final expiryParts = expiryDate.split('/');
      if (expiryParts.length == 2) {
        final month = int.tryParse(expiryParts[0]) ?? 0;
        final year = int.tryParse(expiryParts[1]) ?? 0;
        final now = DateTime.now();
        final fullYear = 2000 + year;
        if (month < 1 || month > 12) {
          return PaymentResult(
            success: false,
            reference: '',
            error: 'Invalid expiry month.',
          );
        }
        if (fullYear < now.year || (fullYear == now.year && month < now.month)) {
          return PaymentResult(
            success: false,
            reference: '',
            error: 'Your card has expired.',
          );
        }
      }

      // NOTE: In a real app you would send cardNumber, expiry, CVV to your
      // backend / Stripe / Flutterwave — never store them client-side.
      debugPrint('Card validated for: $cardholderName, email: $email');

      return PaymentResult(
        success: true,
        reference: 'card_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      debugPrint('Card payment error: $e');
      return PaymentResult(
        success: false,
        reference: '',
        error: e.toString(),
      );
    }
  }

  /// Luhn algorithm for basic card number validation
  static bool _luhnCheck(String number) {
    int sum = 0;
    bool alternate = false;
    for (int i = number.length - 1; i >= 0; i--) {
      int digit = int.tryParse(number[i]) ?? 0;
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  /// Process M-Pesa payment using Daraja API
  static Future<PaymentResult> chargeMpesa({
    required String phoneNumber,
    required double amountKES,
    required String recipeId,
    required String recipeName,
    required String consumerKey,
    required String consumerSecret,
    required String shortCode,
    required String passKey,
  }) async {
    try {
      debugPrint(
          'Processing M-Pesa payment: $amountKES KES for $recipeName');

      // Step 1: Get OAuth access token
      final token = await _getMpesaAccessToken(consumerKey, consumerSecret);
      if (token == null) {
        return PaymentResult(
          success: false,
          reference: '',
          error: 'Failed to authenticate with M-Pesa',
        );
      }

      // Step 2: Initiate STK push
      final initiateResult = await _initiateMpesaStkPush(
        token: token,
        phoneNumber: phoneNumber,
        amount: amountKES.toInt(),
        shortCode: shortCode,
        passKey: passKey,
        accountReference: recipeId,
        description: recipeName,
      );

      if (!initiateResult.success) {
        return initiateResult;
      }

      // Step 3: Poll for final transaction status
      final checkoutRequestId = initiateResult.reference;
      debugPrint('STK Push accepted. CheckoutRequestID: $checkoutRequestId. Starting status polling...');
      
      final finalResult = await _pollMpesaTransactionStatus(
        token: token,
        checkoutRequestId: checkoutRequestId,
        shortCode: shortCode,
        passKey: passKey,
      );

      return finalResult;
    } catch (e) {
      debugPrint('M-Pesa payment error: $e');
      return PaymentResult(
        success: false,
        reference: '',
        error: e.toString(),
      );
    }
  }

  /// Poll M-Pesa transaction status
  static Future<PaymentResult> _pollMpesaTransactionStatus({
    required String token,
    required String checkoutRequestId,
    required String shortCode,
    required String passKey,
  }) async {
    const int maxRetries = 7; // 7 retries * 10 seconds = 70 seconds total
    const int delaySeconds = 10;

    for (int i = 0; i < maxRetries; i++) {
      await Future.delayed(const Duration(seconds: delaySeconds));
      debugPrint('Polling M-Pesa status (Attempt ${i + 1}/$maxRetries)...');

      try {
        final timestamp = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
        final password = base64Encode(
          utf8.encode('$shortCode$passKey$timestamp'),
        );

        final body = {
          'BusinessShortCode': shortCode,
          'Password': password,
          'Timestamp': timestamp,
          'CheckoutRequestID': checkoutRequestId,
        };

        final response = await http
            .post(
              Uri.parse(
                'https://sandbox.safaricom.co.ke/mpesa/stkpushquery/v1/query',
              ),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 5));

        debugPrint('Query response (${response.statusCode}): ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          
          if (data.containsKey('ResultCode')) {
            final resultCode = data['ResultCode'].toString();
            final resultDesc = data['ResultDesc'] ?? 'Transaction failed';
            
            if (resultCode == '0') {
              debugPrint('M-Pesa transaction completed successfully.');
              return PaymentResult(
                success: true,
                reference: checkoutRequestId,
              );
            } else {
              debugPrint('M-Pesa transaction failed with code $resultCode: $resultDesc');
              return PaymentResult(
                success: false,
                reference: '',
                error: resultDesc,
              );
            }
          }
          debugPrint('Transaction query successful, but no ResultCode yet. Continuing...');
        } else if (response.statusCode == 429) {
          debugPrint('Safaricom rate limit (Spike Arrest) hit. Waiting for next poll...');
        } else {
          try {
            final data = jsonDecode(response.body);
            final errorMessage = data['errorMessage']?.toString() ?? '';
            if (errorMessage.toLowerCase().contains('being processed')) {
              debugPrint('Transaction is still being processed by customer. Continuing...');
              continue;
            }
            debugPrint('Query failed with message: $errorMessage');
          } catch (_) {
            debugPrint('Failed to parse query error response body');
          }
        }
      } catch (e) {
        debugPrint('Error during M-Pesa status query: $e');
      }
    }

    return const PaymentResult(
      success: false,
      reference: '',
      error: 'M-Pesa payment verification timed out. If your phone prompted you, please make sure you entered your PIN.',
    );
  }

  /// Get M-Pesa OAuth access token
  static Future<String?> _getMpesaAccessToken(
    String consumerKey,
    String consumerSecret,
  ) async {
    try {
      if (consumerKey.isEmpty || consumerSecret.isEmpty) {
        debugPrint('M-Pesa credentials are empty');
        return null;
      }

      final auth = base64Encode(
        utf8.encode('$consumerKey:$consumerSecret'),
      );

      final response = await http
          .get(
            Uri.parse(
              'https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials',
            ),
            headers: {
              'Authorization': 'Basic $auth',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('OAuth Response Code: ${response.statusCode}');
      debugPrint('OAuth Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'];
        if (token != null) {
          debugPrint('OAuth token obtained successfully');
          return token;
        }
        return null;
      } else {
        debugPrint(
            'OAuth error: ${response.statusCode} - ${response.reasonPhrase}\nBody: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error getting M-Pesa token: $e');
      return null;
    }
  }

  /// Initiate M-Pesa STK push
  static Future<PaymentResult> _initiateMpesaStkPush({
    required String token,
    required String phoneNumber,
    required int amount,
    required String shortCode,
    required String passKey,
    required String accountReference,
    required String description,
  }) async {
    try {
      // Clean phone number (convert 0712345678 to 254712345678)
      String formattedPhone = phoneNumber.replaceFirst(RegExp(r'^0'), '254');

      // Generate timestamp for STK push (YYYYMMDDHHmmss)
      final timestamp = DateFormat('yyyyMMddHHmmss').format(DateTime.now());

      // Generate password
      final password = base64Encode(
        utf8.encode(
          '$shortCode$passKey$timestamp',
        ),
      );

      final body = {
        'BusinessShortCode': shortCode,
        'Password': password,
        'Timestamp': timestamp,
        'TransactionType': 'CustomerPayBillOnline',
        'Amount': amount,
        'PartyA': formattedPhone,
        'PartyB': shortCode,
        'PhoneNumber': formattedPhone,
        'CallBackURL':
            'https://your-domain.com/mpesa/callback', // TODO: Update with your callback URL
        'AccountReference': accountReference,
        'TransactionDesc': description,
      };

      final response = await http
          .post(
            Uri.parse(
              'https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest',
            ),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      debugPrint('STK Push response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['ResponseCode'] == '0') {
          return PaymentResult(
            success: true,
            reference: data['CheckoutRequestID'] ?? 'mpesa_${DateTime.now().millisecondsSinceEpoch}',
          );
        } else {
          return PaymentResult(
            success: false,
            reference: '',
            error: data['ResponseDescription'] ?? 'M-Pesa error',
          );
        }
      } else {
        return PaymentResult(
          success: false,
          reference: '',
          error: 'STK Push failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('STK Push error: $e');
      return PaymentResult(
        success: false,
        reference: '',
        error: e.toString(),
      );
    }
  }

  /// Validate phone number format
  static bool isValidPhoneNumber(String phone) {
    // Accept formats: 0712345678, 254712345678, +254712345678
    final regex = RegExp(r'^([0+]?254|0)([0-9]{9})$');
    return regex.hasMatch(phone.replaceAll(' ', ''));
  }
}

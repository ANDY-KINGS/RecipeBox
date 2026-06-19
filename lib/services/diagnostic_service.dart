import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;


class DiagnosticService {
  static Future<Map<String, dynamic>> runDiagnostics() async {
    final results = <String, dynamic>{
      'timestamp': DateTime.now().toString(),
      'checks': {},
    };

    // Check Firebase Authentication
    results['checks']['firebase_auth'] = await _checkFirebaseAuth();

    // Check Firebase Firestore
    results['checks']['firebase_firestore'] = await _checkFirestore();

    // Check Internet Connection
    results['checks']['internet'] = await _checkInternetConnection();

    // Check M-Pesa Connectivity
    results['checks']['mpesa_api'] = await _checkMpesaApi();

    return results;
  }

  static Future<Map<String, dynamic>> _checkFirebaseAuth() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      return {
        'status': 'ok',
        'user_logged_in': currentUser != null,
        'user_email': currentUser?.email ?? 'None',
        'email_verified': currentUser?.emailVerified ?? false,
        'message': currentUser != null
            ? 'Firebase Auth is working'
            : 'No user logged in',
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Firebase Auth error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> _checkFirestore() async {
    try {
      await FirebaseFirestore.instance
          .collection('test')
          .doc('connectivity')
          .get();

      return {
        'status': 'ok',
        'message': 'Firestore is accessible',
        'last_check': DateTime.now().toString(),
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Firestore error: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> _checkInternetConnection() async {
    try {
      final response =
          await http.get(Uri.parse('https://www.google.com')).timeout(
        const Duration(seconds: 5),
      );

      return {
        'status': response.statusCode == 200 ? 'ok' : 'warning',
        'message':
            'Internet connection ${response.statusCode == 200 ? 'working' : 'unstable'}',
        'response_code': response.statusCode,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'No internet connection: $e',
      };
    }
  }

  static Future<Map<String, dynamic>> _checkMpesaApi() async {
    try {
      const testUrl = 'https://sandbox.safaricom.co.ke/oauth/v1/generate';

      final response = await http.get(
        Uri.parse('$testUrl?grant_type=client_credentials'),
        headers: {
          'Authorization': 'Basic invalid_test',
        },
      ).timeout(const Duration(seconds: 5));

      // We expect a 401 (unauthorized) since we're using invalid credentials
      // If we get anything else, the API might have issues
      return {
        'status': response.statusCode == 401 ? 'ok' : 'warning',
        'message': 'M-Pesa API ${response.statusCode == 401 ? 'reachable' : 'status: ${response.statusCode}'}',
        'response_code': response.statusCode,
      };
    } catch (e) {
      return {
        'status': 'error',
        'message': 'M-Pesa API unreachable: $e',
      };
    }
  }

  static void printDiagnosticsReport(Map<String, dynamic> diagnostics) {
    debugPrint('═══ RECIPEBOX DIAGNOSTICS ═══');
    debugPrint('Timestamp: ${diagnostics['timestamp']}');
    debugPrint('');

    final checks = diagnostics['checks'] as Map<String, dynamic>;
    for (final entry in checks.entries) {
      final status = entry.value['status'] ?? 'unknown';
      final statusIcon = status == 'ok'
          ? '✅'
          : status == 'warning'
              ? '⚠️'
              : '❌';

      debugPrint('$statusIcon ${entry.key}');
      debugPrint('   Status: $status');

      final message = entry.value['message'];
      if (message != null) {
        debugPrint('   Message: $message');
      }

      entry.value.forEach((key, value) {
        if (key != 'status' && key != 'message') {
          debugPrint('   $key: $value');
        }
      });

      debugPrint('');
    }
    debugPrint('═══════════════════════════════');
  }
}

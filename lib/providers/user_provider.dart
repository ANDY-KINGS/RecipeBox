import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:math';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class UserProvider extends ChangeNotifier {
  User? _firebaseUser;
  String _displayName = '';
  String _email = '';
  String _role = 'user';
  String _adminTitle = '';
  String _restaurantName = '';
  String _restaurantLogo = '';
  String _restaurantBanner = '';
  String _restaurantDescription = '';

  User? get currentUser => _firebaseUser;
  String get displayName => _displayName;
  String get email => _email;
  String get role => _role;
  String get adminTitle => _adminTitle;
  String get restaurantName => _restaurantName;
  String get restaurantLogo => _restaurantLogo;
  String get restaurantBanner => _restaurantBanner;
  String get restaurantDescription => _restaurantDescription;
  bool get isAdmin => _role == 'admin';
  bool get isLoggedIn => _firebaseUser != null;
  String get firstName => _displayName.split(' ').first;
  String get initials {
    final parts = _displayName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  Future<void> setUser(User? user) async {
    _firebaseUser = user;
    if (user != null) {
      await _fetchUserData(user.uid);
    } else {
      _clearData();
    }
    notifyListeners();
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _displayName = data['displayName'] ?? '';
        _email = data['email'] ?? '';
        _role = data['role'] ?? 'user';
        _adminTitle = data['adminTitle'] ?? '';
        _restaurantName = data['restaurantName'] ?? '';
        _restaurantLogo = data['restaurantLogo'] ?? '';
        _restaurantBanner = data['restaurantBanner'] ?? '';
        _restaurantDescription = data['restaurantDescription'] ?? '';
      }
    } catch (e) {
      debugPrint('Error fetching user data: $e');
    }
    notifyListeners();
  }

  void _clearData() {
    _firebaseUser = null;
    _displayName = '';
    _email = '';
    _role = 'user';
    _adminTitle = '';
    _restaurantName = '';
    _restaurantLogo = '';
    _restaurantBanner = '';
    _restaurantDescription = '';
  }

  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String adminTitle = '',
    String restaurantName = '',
  }) async {
    try {
      final userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'displayName': name.trim(),
        'email': email.trim(),
        'role': role,
        'adminTitle': adminTitle.trim(),
        'restaurantName': restaurantName.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'emailVerified': false,
      });

      // Send verification email
      await userCredential.user!.sendEmailVerification();

      // Sign out the user immediately - they must verify email and log in
      await FirebaseAuth.instance.signOut();

      return 'SUCCESS';
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Invalid email address.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        default:
          return e.message ?? 'Registration failed.';
      }
    } catch (e) {
      return 'An unexpected error occurred.';
    }
  }

  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      // Validate inputs
      if (email.trim().isEmpty) {
        return 'Please enter your email address.';
      }
      if (password.isEmpty) {
        return 'Please enter your password.';
      }

      // Attempt login
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      debugPrint('Login successful for: ${userCredential.user!.email}');

      // Check if email is verified
      if (!userCredential.user!.emailVerified) {
        // Sign out the user since email is not verified
        await FirebaseAuth.instance.signOut();
        return 'Please verify your email before logging in.\n\nCheck your inbox for the verification link. If you don\'t see it, you can request a new one on the register screen.';
      }

      return 'SUCCESS';
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email address.\n\nPlease check the email or register a new account.';
        case 'wrong-password':
          return 'Incorrect password.\n\nPlease try again or use "Forgot Password" to reset it.';
        case 'invalid-email':
          return 'Invalid email address format.\n\nPlease enter a valid email.';
        case 'user-disabled':
          return 'This account has been disabled.\n\nPlease contact support for assistance.';
        case 'invalid-credential':
          return 'Invalid email or password.\n\nPlease check and try again.';
        case 'network-request-failed':
          return 'Network connection failed.\n\nPlease check your internet connection and try again.';
        case 'too-many-requests':
          return 'Too many login attempts.\n\nPlease try again later or reset your password.';
        default:
          return 'Login failed: ${e.message ?? 'Unknown error'}\n\nError code: ${e.code}';
      }
    } catch (e) {
      debugPrint('Unexpected login error: $e');
      return 'An unexpected error occurred during login.\n\nError: $e';
    }
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    _clearData();
    notifyListeners();
  }

  Future<String> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: [
          'email',
          'https://www.googleapis.com/auth/userinfo.profile',
        ],
        serverClientId: '726158276528-cl1u7eois2u9nsumn4fn62ot1a5jr62l.apps.googleusercontent.com', // Web client ID for ID token verification
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return 'Google sign-in was cancelled.';
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);

      // Check if this is a new user
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        // Create new user document
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'displayName': googleUser.displayName ?? '',
          'email': googleUser.email,
          'role': 'user',
          'adminTitle': '',
          'restaurantName': '',
          'createdAt': FieldValue.serverTimestamp(),
          'emailVerified': userCredential.user!.emailVerified,
        });
      }

      // Check if email is verified
      // For Google, email is auto-verified, so we allow login
      if (userCredential.user!.emailVerified) {
        return 'SUCCESS';
      }

      // If for some reason email is not verified, request verification
      await userCredential.user!.sendEmailVerification();
      await FirebaseAuth.instance.signOut();
      return 'Please verify your email before logging in.\n\nCheck your inbox for the verification link.';
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error (Google): ${e.code} - ${e.message}');
      switch (e.code) {
        case 'account-exists-with-different-credential':
          return 'An account exists with a different sign-in method.\n\nPlease use the method you originally signed up with.';
        case 'invalid-credential':
          return 'Invalid credentials. Please try again.';
        case 'operation-not-allowed':
          return 'Google sign-in is not enabled. Please contact support.';
        case 'user-disabled':
          return 'This account has been disabled.\n\nPlease contact support for assistance.';
        case 'network-request-failed':
          return 'Network connection failed.\n\nPlease check your internet connection and try again.';
        default:
          return 'Google sign-in failed: ${e.message ?? 'Unknown error'}';
      }
    } catch (e) {
      debugPrint('Unexpected Google sign-in error: $e');
      return 'An unexpected error occurred during Google sign-in.\n\nError: $e';
    }
  }

  Future<String> signInWithApple() async {
    // Apple Sign-In is not supported on web platform
    if (kIsWeb) {
      debugPrint('Apple Sign-In attempted on web platform - not supported');
      return 'Apple Sign-In is not available on web.\n\nPlease use Google Sign-In or Email/Password login instead.';
    }

    try {
      final rawNonce = _generateNonce();
      final bytes = utf8.encode(rawNonce);
      final digest = sha256.convert(bytes);
      final hashNonce = base64Url.encode(digest.bytes).replaceAll('=', '');

      final appleIdCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashNonce,
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleIdCredential.identityToken,
        rawNonce: rawNonce,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(oauthCredential);

      // Check if this is a new user
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      String displayName = '';
      if (appleIdCredential.givenName != null ||
          appleIdCredential.familyName != null) {
        displayName =
            '${appleIdCredential.givenName ?? ''} ${appleIdCredential.familyName ?? ''}'
                .trim();
      } else if (userCredential.user!.displayName != null) {
        displayName = userCredential.user!.displayName!;
      }

      if (!userDoc.exists) {
        // Create new user document
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'displayName': displayName,
          'email': userCredential.user!.email ?? appleIdCredential.email,
          'role': 'user',
          'adminTitle': '',
          'restaurantName': '',
          'createdAt': FieldValue.serverTimestamp(),
          'emailVerified': userCredential.user!.emailVerified,
        });
      }

      // Check if email is verified
      // For Apple, email is usually auto-verified, so we allow login
      if (userCredential.user!.emailVerified) {
        return 'SUCCESS';
      }

      // If for some reason email is not verified, request verification
      await userCredential.user!.sendEmailVerification();
      await FirebaseAuth.instance.signOut();
      return 'Please verify your email before logging in.\n\nCheck your inbox for the verification link.';
    } on SignInWithAppleAuthorizationException catch (e) {
      debugPrint('Apple Sign-in Authorization Error: ${e.code}');
      if (e.code == AuthorizationErrorCode.canceled) {
        return 'Apple sign-in was cancelled.';
      }
      return 'Apple sign-in failed: ${e.message}';
    } on TypeError catch (e) {
      debugPrint('Apple Sign-in TypeError: $e');
      return 'Apple sign-in is not available on this platform.\n\nPlease try Google Sign-In or Email/Password login instead.';
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error (Apple): ${e.code} - ${e.message}');
      switch (e.code) {
        case 'account-exists-with-different-credential':
          return 'An account exists with a different sign-in method.\n\nPlease use the method you originally signed up with.';
        case 'invalid-credential':
          return 'Invalid credentials. Please try again.';
        case 'operation-not-allowed':
          return 'Apple sign-in is not enabled. Please contact support.';
        case 'user-disabled':
          return 'This account has been disabled.\n\nPlease contact support for assistance.';
        case 'network-request-failed':
          return 'Network connection failed.\n\nPlease check your internet connection and try again.';
        default:
          return 'Apple sign-in failed: ${e.message ?? 'Unknown error'}';
      }
    } catch (e) {
      debugPrint('Unexpected Apple sign-in error: $e');
      return 'An unexpected error occurred during Apple sign-in.\n\nError: $e';
    }
  }

  Future<String> resetPassword(String email) async {
    try {
      // Validate email input
      if (email.trim().isEmpty) {
        return 'Please enter your email address.';
      }
      if (!email.contains('@')) {
        return 'Please enter a valid email address.';
      }

      // Send password reset email
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.trim(),
      );

      return 'SUCCESS';
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error (Password Reset): ${e.code} - ${e.message}');
      
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email address.\n\nPlease check the email or create a new account.';
        case 'invalid-email':
          return 'Invalid email address format.\n\nPlease enter a valid email.';
        case 'too-many-requests':
          return 'Too many password reset attempts.\n\nPlease try again later.';
        case 'network-request-failed':
          return 'Network connection failed.\n\nPlease check your internet connection and try again.';
        default:
          return 'Password reset failed: ${e.message ?? 'Unknown error'}';
      }
    } catch (e) {
      debugPrint('Unexpected password reset error: $e');
      return 'An unexpected error occurred.\n\nError: $e';
    }
  }

  // Helper function to generate nonce for Apple Sign-in
  String _generateNonce() {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    final values = List<int>.generate(32, (i) => charset.codeUnitAt(random.nextInt(charset.length)));
    return String.fromCharCodes(values);
  }
}
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static final FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBKG_BqcuHFSPemWmuiXRdu5eNGrbYvaeA',
    appId: '1:726158276528:web:23e696aaff8bf5c06e4875',
    messagingSenderId: '726158276528',
    projectId: 'recipebox5',
    authDomain: 'recipebox5.firebaseapp.com',
    storageBucket: 'recipebox5.firebasestorage.app',
    measurementId: 'G-W2DXK7G88S',
  );

  static final FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBeQJtxniwhmXqleK3LxPg5L5u7pNfQuMQ',
    appId: '1:726158276528:android:3847a21853307b476e4875',
    messagingSenderId: '726158276528',
    projectId: 'recipebox5',
    storageBucket: 'recipebox5.firebasestorage.app',
  );

  static final FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBsUQSUm6BC6fpwoYbMFd3khj1EhdxckqA',
    appId: '1:726158276528:ios:25c2205105cc2d636e4875',
    messagingSenderId: '726158276528',
    projectId: 'recipebox5',
    storageBucket: 'recipebox5.firebasestorage.app',
    iosBundleId: 'com.example.recipebox',
  );

  static final FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBsUQSUm6BC6fpwoYbMFd3khj1EhdxckqA',
    appId: '1:726158276528:ios:25c2205105cc2d636e4875',
    messagingSenderId: '726158276528',
    projectId: 'recipebox5',
    storageBucket: 'recipebox5.firebasestorage.app',
    iosBundleId: 'com.example.recipebox',
  );

  static final FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_AUTH_DOMAIN',
    storageBucket: 'YOUR_STORAGE_BUCKET',
  );
}
// Replace this file by running: dart pub global activate flutterfire_cli && flutterfire configure
// Values below are placeholders so the project compiles until you connect a real Firebase project.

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
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_FIREBASE_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-pantry-placeholder',
    storageBucket: 'smart-pantry-placeholder.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_FIREBASE_IOS_API_KEY',
    appId: '1:000000000000:ios:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-pantry-placeholder',
    storageBucket: 'smart-pantry-placeholder.appspot.com',
    iosBundleId: 'com.example.smartPantry',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_FIREBASE_WEB_API_KEY',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'smart-pantry-placeholder',
    authDomain: 'smart-pantry-placeholder.firebaseapp.com',
    storageBucket: 'smart-pantry-placeholder.appspot.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_FIREBASE_WINDOWS_API_KEY',
    appId: '1:000000000000:web:0000000000000000000001',
    messagingSenderId: '000000000000',
    projectId: 'smart-pantry-placeholder',
    authDomain: 'smart-pantry-placeholder.firebaseapp.com',
    storageBucket: 'smart-pantry-placeholder.appspot.com',
  );
}

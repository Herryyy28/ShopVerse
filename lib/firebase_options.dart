// File generated manually from Firebase Console config.
// Project: shopverse-e2b30
// Run `flutterfire configure` if you need to regenerate this file.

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDvk5r0Kde9tfWlMBm_nnNdBrBPn3fmX2o',
    appId: '1:132949386578:web:6f832e7394687151c7468b',
    messagingSenderId: '132949386578',
    projectId: 'shopverse-e2b30',
    authDomain: 'shopverse-e2b30.firebaseapp.com',
    storageBucket: 'shopverse-e2b30.firebasestorage.app',
    measurementId: 'G-N9YP26KH9Y',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDvk5r0Kde9tfWlMBm_nnNdBrBPn3fmX2o',
    appId: '1:132949386578:android:9fc74ffecc02bc65c7468b',
    messagingSenderId: '132949386578',
    projectId: 'shopverse-e2b30',
    storageBucket: 'shopverse-e2b30.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDvk5r0Kde9tfWlMBm_nnNdBrBPn3fmX2o',
    appId: '1:132949386578:ios:2c244df6d51b4519c7468b',
    messagingSenderId: '132949386578',
    projectId: 'shopverse-e2b30',
    storageBucket: 'shopverse-e2b30.firebasestorage.app',
    iosBundleId: 'com.example.shopverse',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDvk5r0Kde9tfWlMBm_nnNdBrBPn3fmX2o',
    appId: '1:132949386578:ios:2c244df6d51b4519c7468b',
    messagingSenderId: '132949386578',
    projectId: 'shopverse-e2b30',
    storageBucket: 'shopverse-e2b30.firebasestorage.app',
    iosBundleId: 'com.example.shopverse',
  );

  // Windows uses the web SDK configuration (standard for Flutter Windows + Firebase)
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDvk5r0Kde9tfWlMBm_nnNdBrBPn3fmX2o',
    appId: '1:132949386578:web:6f832e7394687151c7468b',
    messagingSenderId: '132949386578',
    projectId: 'shopverse-e2b30',
    authDomain: 'shopverse-e2b30.firebaseapp.com',
    storageBucket: 'shopverse-e2b30.firebasestorage.app',
    measurementId: 'G-N9YP26KH9Y',
  );
}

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ✅ Project: kasir-41709
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDhwscwd0KfG-UL5MdOaAMMN2OXZbkn-2E',
    appId: '1:535323340989:web:94b6d3f36391afc58f07d4',
    messagingSenderId: '535323340989',
    projectId: 'kasir-41709',
    authDomain: 'kasir-41709.firebaseapp.com',
    storageBucket: 'kasir-41709.firebasestorage.app',
    measurementId: 'G-5MPHSY2EQ8',
  );

  // ✅ Android — dari google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD0tlcgL__i7qb_yePopp-_OuxI4XQCuKo',
    appId: '1:535323340989:android:b683a5dae85723578f07d4',
    messagingSenderId: '535323340989',
    projectId: 'kasir-41709',
    storageBucket: 'kasir-41709.firebasestorage.app',
  );

  // ⚠️ iOS — isi nanti jika build ke iOS
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDhwscwd0KfG-UL5MdOaAMMN2OXZbkn-2E',
    appId: '1:535323340989:ios:XXXXXXXXXXXXXXXX',
    messagingSenderId: '535323340989',
    projectId: 'kasir-41709',
    storageBucket: 'kasir-41709.firebasestorage.app',
    iosClientId: 'YOUR_IOS_CLIENT_ID',
    iosBundleId: 'com.example.flutterPosApp',
  );
}

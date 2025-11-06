
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
    apiKey: 'AIzaSyBDI_34JRBgijyYI_HpwGityh1BqOaAyOI',
    appId: '1:975972735845:web:ae1621efde44c1e4071f8c',
    messagingSenderId: '975972735845',
    projectId: 'fashion-44320',
    authDomain: 'fashion-44320.firebaseapp.com',
    storageBucket: 'fashion-44320.firebasestorage.app',
    measurementId: 'G-30J2D1W7YL',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA_5md6XJLEqhMoyJOJvwkZF0Iw6TwvjhQ',
    appId: '1:975972735845:android:b1b782d7333a7fd4071f8c',
    messagingSenderId: '975972735845',
    projectId: 'fashion-44320',
    storageBucket: 'fashion-44320.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDnBhIt-3RepvUdoUHAgOpWn-u5rf4fGj8',
    appId: '1:975972735845:ios:0c26808fa9d7c97f071f8c',
    messagingSenderId: '975972735845',
    projectId: 'fashion-44320',
    storageBucket: 'fashion-44320.firebasestorage.app',
    iosBundleId: 'com.example.fashionApp105',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDnBhIt-3RepvUdoUHAgOpWn-u5rf4fGj8',
    appId: '1:975972735845:ios:0c26808fa9d7c97f071f8c',
    messagingSenderId: '975972735845',
    projectId: 'fashion-44320',
    storageBucket: 'fashion-44320.firebasestorage.app',
    iosBundleId: 'com.example.fashionApp105',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBDI_34JRBgijyYI_HpwGityh1BqOaAyOI',
    appId: '1:975972735845:web:a07ef0fa19d39597071f8c',
    messagingSenderId: '975972735845',
    projectId: 'fashion-44320',
    authDomain: 'fashion-44320.firebaseapp.com',
    storageBucket: 'fashion-44320.firebasestorage.app',
    measurementId: 'G-T50G93EVSF',
  );
}

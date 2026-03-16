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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyC618i1Sdr17rfjlSOGSGgUiQxU37r_oXA',
    appId: '1:712254973347:web:soumiya-rehabx',
    messagingSenderId: '712254973347',
    projectId: 'soumiya-rehabx',
    authDomain: 'soumiya-rehabx.firebaseapp.com',
    databaseURL: 'https://soumiya-rehabx-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'soumiya-rehabx.firebasestorage.app',
    measurementId: 'G-MEASUREMENT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC618i1Sdr17rfjlSOGSGgUiQxU37r_oXA',
    appId: '1:712254973347:android:8d8da4c26a8b95c60b6616',
    messagingSenderId: '712254973347',
    projectId: 'soumiya-rehabx',
    databaseURL: 'https://soumiya-rehabx-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'soumiya-rehabx.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC618i1Sdr17rfjlSOGSGgUiQxU37r_oXA',
    appId: '1:712254973347:ios:soumiya-rehabx',
    messagingSenderId: '712254973347',
    projectId: 'soumiya-rehabx',
    databaseURL: 'https://soumiya-rehabx-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'soumiya-rehabx.firebasestorage.app',
    iosBundleId: 'com.example.soumiyaApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC618i1Sdr17rfjlSOGSGgUiQxU37r_oXA',
    appId: '1:712254973347:macos:soumiya-rehabx',
    messagingSenderId: '712254973347',
    projectId: 'soumiya-rehabx',
    databaseURL: 'https://soumiya-rehabx-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'soumiya-rehabx.firebasestorage.app',
  );
}

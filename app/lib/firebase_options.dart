// Firebase configuration for project fixly-39b04 (Spark plan).
//
// Written manually in the shape `flutterfire configure` generates:
// Android values come from android/app/google-services.json, web
// values from the Firebase console web app registration.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for '
          '$defaultTargetPlatform - only Android and web are registered '
          'for fixly-39b04.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for fuchsia.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAZdcwyhKD-aMTHOIDSt45SWKgox8eoJK8',
    appId: '1:248829906578:web:9898f530ddff2e2ee7204b',
    messagingSenderId: '248829906578',
    projectId: 'fixly-39b04',
    authDomain: 'fixly-39b04.firebaseapp.com',
    storageBucket: 'fixly-39b04.firebasestorage.app',
    measurementId: 'G-B24R0G3Y7W',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCThDnCi2ss-1-WA_9I6ay7lJEITKfO28Y',
    appId: '1:248829906578:android:fc28030cc532389ee7204b',
    messagingSenderId: '248829906578',
    projectId: 'fixly-39b04',
    storageBucket: 'fixly-39b04.firebasestorage.app',
  );
}

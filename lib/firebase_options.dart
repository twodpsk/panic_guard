// ignore_for_file: constant_identifier_names
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCDOZ8bGv5LSc4ay9e5BT29TnykCyoMQDg',
    appId: '1:897883469908:android:d2dc760000e4144900d5c1',
    messagingSenderId: '897883469908',
    projectId: 'panicguard-2ee40',
    storageBucket: 'panicguard-2ee40.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDtLyl2bY5quydkHV1HVYJBhGZojSIkJPU',
    appId: '1:897883469908:ios:f6ed9773128e6eac00d5c1',
    messagingSenderId: '897883469908',
    projectId: 'panicguard-2ee40',
    storageBucket: 'panicguard-2ee40.firebasestorage.app',
    iosBundleId: 'com.yena.test06app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'panicguard-2ee40',
    storageBucket: 'panicguard-2ee40.appspot.com',
  );
}
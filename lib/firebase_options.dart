import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Firebase configuration provisioned from `firebase-applet-config.json`
/// for project `gen-lang-client-0165148269` (region `europe-west3`).
class DefaultFirebaseOptions {
  static const String firestoreDatabaseId =
      'ai-studio-secondhandmercat-fa09be66-ee18-4580-9133-e4b7ccd3d036';

  static const String oAuthClientId =
      '1038983272854-4ina9fe05bch5jet9f08h61t6hpe7boq.apps.googleusercontent.com';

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
        return web;
      case TargetPlatform.windows:
        return web;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCqCymICOMGyPcVbZUOw8KmHqoMhK1AUIM',
    appId: '1:1038983272854:web:83d17f10e4c6783cea65b7',
    messagingSenderId: '1038983272854',
    projectId: 'gen-lang-client-0165148269',
    authDomain: 'gen-lang-client-0165148269.firebaseapp.com',
    storageBucket: 'gen-lang-client-0165148269.firebasestorage.app',
  );

  // Configured from android/app/google-services.json (paris.rewear.rewear_paris).
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD4WpZaEewcfNZabixfRyTIWvqpQagSI28',
    appId: '1:1038983272854:android:11d90d66ccccbb54ea65b7',
    messagingSenderId: '1038983272854',
    projectId: 'gen-lang-client-0165148269',
    authDomain: 'gen-lang-client-0165148269.firebaseapp.com',
    storageBucket: 'gen-lang-client-0165148269.firebasestorage.app',
  );

  // Register an iOS app in Firebase Console for native APNs / iOS Google Sign-In.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCqCymICOMGyPcVbZUOw8KmHqoMhK1AUIM',
    appId: '1:1038983272854:web:83d17f10e4c6783cea65b7',
    messagingSenderId: '1038983272854',
    projectId: 'gen-lang-client-0165148269',
    authDomain: 'gen-lang-client-0165148269.firebaseapp.com',
    storageBucket: 'gen-lang-client-0165148269.firebasestorage.app',
    iosBundleId: 'paris.rewear.rewearParis',
  );
}

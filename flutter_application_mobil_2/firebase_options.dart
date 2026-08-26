import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not supported in this placeholder.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'PLACEHOLDER_API_KEY',
          appId: 'PLACEHOLDER_APP_ID',
          messagingSenderId: 'PLACEHOLDER_SENDER_ID',
          projectId: 'PLACEHOLDER_PROJECT_ID',
          storageBucket: 'PLACEHOLDER_BUCKET',
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
      case TargetPlatform.fuchsia:
        throw UnsupportedError('Platform not configured in placeholder.');
    }
  }
}
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// پیکربندی Firebase اختصاصی پروژه متصل‌شده: gen-lang-client-0273493785
/// نکته مهم:
/// 1) برای بیلد Android، فایل google-services.json را از Firebase Console دانلود کرده و در مسیر
///    android/app/google-services.json قرار دهید و مقادیر android زیر را با flutterfire configure یا از روی فایل به‌روزرسانی کنید.
/// 2) برای بیلد iOS، فایل GoogleService-Info.plist را در مسیر ios/Runner/GoogleService-Info.plist قرار دهید.
class DefaultFirebaseOptions {
  static const String firestoreDatabaseId =
      'ai-studio-a99245a3-0d19-4be8-b88c-d2bd02f38e0e';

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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCQIIL--7SnHNQ-_JICO09jmkNY1MUY2sg',
    appId: '1:303511953674:web:f78c89fe04255925089af3',
    messagingSenderId: '303511953674',
    projectId: 'gen-lang-client-0273493785',
    authDomain: 'gen-lang-client-0273493785.firebaseapp.com',
    storageBucket: 'gen-lang-client-0273493785.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCQIIL--7SnHNQ-_JICO09jmkNY1MUY2sg',
    appId: '1:303511953674:web:f78c89fe04255925089af3',
    messagingSenderId: '303511953674',
    projectId: 'gen-lang-client-0273493785',
    storageBucket: 'gen-lang-client-0273493785.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCQIIL--7SnHNQ-_JICO09jmkNY1MUY2sg',
    appId: '1:303511953674:web:f78c89fe04255925089af3',
    messagingSenderId: '303511953674',
    projectId: 'gen-lang-client-0273493785',
    storageBucket: 'gen-lang-client-0273493785.firebasestorage.app',
    iosBundleId: 'com.keyhan.messenger',
  );
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';

/// دسترسی مرکزی به پایگاه‌داده Cloud Firestore پروژه کیهان
FirebaseFirestore get keyhanFirestore {
  final dbId = DefaultFirebaseOptions.firestoreDatabaseId;
  if (dbId.isEmpty || dbId == '(default)') {
    return FirebaseFirestore.instance;
  }
  return FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: dbId,
  );
}

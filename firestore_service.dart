import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/device_model.dart';
import '../models/user_model.dart';
import 'firestore_instance.dart';

class FirestoreService {
  final FirebaseFirestore _db = keyhanFirestore;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  Stream<UserModel?> watchUser(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Future<UserModel?> getUser(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    return doc.exists ? UserModel.fromFirestore(doc) : null;
  }

  Future<List<UserModel>> searchUsersByUsername(String query) async {
    final q = query.trim().toLowerCase().replaceAll('@', '');
    if (q.isEmpty) return [];
    final snap = await _db
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThanOrEqualTo: '$q\uf8ff')
        .limit(20)
        .get();
    return snap.docs
        .map(UserModel.fromFirestore)
        .where((u) => u.uid != uid)
        .toList();
  }

  Future<void> addContact({
    required String contactUid,
    required String aliasName,
  }) async {
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('contacts')
        .doc(contactUid)
        .set({
      'contactUid': contactUid,
      'aliasName': aliasName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeContact(String contactUid) async {
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('contacts')
        .doc(contactUid)
        .delete();
  }

  Stream<List<Map<String, dynamic>>> watchContacts() {
    if (uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(uid)
        .collection('contacts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => d.data()).toList());
  }

  Future<void> blockUser(String targetUid) async {
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('blocked')
        .doc(targetUid)
        .set({
      'blockedUid': targetUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblockUser(String targetUid) async {
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('blocked')
        .doc(targetUid)
        .delete();
  }

  Stream<List<String>> watchBlockedUserIds() {
    if (uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(uid)
        .collection('blocked')
        .snapshots()
        .map((s) => s.docs.map((d) => d.id).toList());
  }

  Future<bool> isBlockedByMe(String targetUid) async {
    if (uid == null) return false;
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('blocked')
        .doc(targetUid)
        .get();
    return doc.exists;
  }

  Stream<List<DeviceModel>> watchDevices() {
    if (uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(uid)
        .collection('devices')
        .orderBy('lastActiveAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(DeviceModel.fromFirestore).toList());
  }

  Future<void> revokeDevice(String deviceId) async {
    if (uid == null) return;
    await _db
        .collection('users')
        .doc(uid)
        .collection('devices')
        .doc(deviceId)
        .delete();
  }

  Future<void> updatePrivacySettings({
    required String privacyLastSeen,
    required String privacyPhoto,
    required bool readReceiptsEnabled,
  }) async {
    if (uid == null) return;
    await _db.collection('users').doc(uid).update({
      'privacyLastSeen': privacyLastSeen,
      'privacyPhoto': privacyPhoto,
      'readReceiptsEnabled': readReceiptsEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

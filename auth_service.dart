import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/crypto/e2ee_service.dart';
import 'firestore_instance.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = keyhanFirestore;
  final E2eeService _e2ee = E2eeService();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential) onAutoVerified,
    required void Function(FirebaseAuthException error) onError,
    int? forceResendingToken,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      forceResendingToken: forceResendingToken,
      verificationCompleted: onAutoVerified,
      verificationFailed: onError,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<UserCredential> signInWithOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    return _auth.signInWithCredential(credential);
  }

  Future<UserCredential> signInWithCredential(PhoneAuthCredential credential) {
    return _auth.signInWithCredential(credential);
  }

  Future<bool> hasCompletedProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists;
  }

  Future<bool> isUsernameAvailable(String username) async {
    final normalized = username.trim().toLowerCase();
    final doc = await _db.collection('usernames').doc(normalized).get();
    return !doc.exists;
  }

  Future<void> createOrUpdateProfile({
    required String displayName,
    required String username,
    String bio = '',
    String photoUrl = '',
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user');

    final normalizedUsername = username.trim().toLowerCase();
    final publicKey = await _e2ee.ensureIdentityKeyPair();
    final now = FieldValue.serverTimestamp();

    final userRef = _db.collection('users').doc(user.uid);
    final privateRef = userRef.collection('private').doc('info');
    final usernameRef = _db.collection('usernames').doc(normalizedUsername);

    await _db.runTransaction((tx) async {
      final existingUser = await tx.get(userRef);
      final existingUsername = await tx.get(usernameRef);

      if (existingUsername.exists && existingUsername.data()?['uid'] != user.uid) {
        throw Exception('این نام کاربری قبلاً انتخاب شده است.');
      }

      if (!existingUser.exists) {
        tx.set(userRef, {
          'uid': user.uid,
          'username': normalizedUsername,
          'displayName': displayName.trim(),
          'bio': bio.trim(),
          'photoUrl': photoUrl,
          'e2eePublicKey': publicKey,
          'isOnline': true,
          'lastSeen': now,
          'privacyLastSeen': 'everyone',
          'privacyPhoto': 'everyone',
          'readReceiptsEnabled': true,
          'createdAt': now,
          'updatedAt': now,
        });
      } else {
        final oldUsername = existingUser.data()?['username'] as String?;
        if (oldUsername != null && oldUsername != normalizedUsername) {
          tx.delete(_db.collection('usernames').doc(oldUsername));
        }
        tx.update(userRef, {
          'username': normalizedUsername,
          'displayName': displayName.trim(),
          'bio': bio.trim(),
          'photoUrl': photoUrl,
          'e2eePublicKey': publicKey,
          'isOnline': true,
          'lastSeen': now,
          'updatedAt': now,
        });
      }

      tx.set(usernameRef, {
        'uid': user.uid,
        'createdAt': now,
      });

      tx.set(
        privateRef,
        {
          'uid': user.uid,
          'phoneNumber': user.phoneNumber ?? 'unknown',
          'twoStepEnabled': false,
          'updatedAt': now,
        },
        SetOptions(merge: true),
      );
    });

    await registerCurrentDevice();
  }

  Future<String> getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString('keyhan_device_id');
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = const Uuid().v4().replaceAll('-', '');
      await prefs.setString('keyhan_device_id', deviceId);
    }
    return deviceId;
  }

  Future<void> registerCurrentDevice({String? fcmToken}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final deviceId = await getOrCreateDeviceId();
    final deviceInfo = DeviceInfoPlugin();
    var deviceName = 'KEYHAN Mobile';
    var platform = 'android';

    if (kIsWeb) {
      platform = 'web';
      deviceName = 'KEYHAN Web';
    } else if (Platform.isAndroid) {
      platform = 'android';
      final info = await deviceInfo.androidInfo;
      deviceName = '${info.brand} ${info.model}';
    } else if (Platform.isIOS) {
      platform = 'ios';
      final info = await deviceInfo.iosInfo;
      deviceName = info.utsname.machine;
    }

    final ref = _db
        .collection('users')
        .doc(user.uid)
        .collection('devices')
        .doc(deviceId);

    final existing = await ref.get();
    final now = FieldValue.serverTimestamp();

    if (!existing.exists) {
      await ref.set({
        'deviceId': deviceId,
        'uid': user.uid,
        'deviceName': deviceName,
        'platform': platform,
        if (fcmToken != null) 'fcmToken': fcmToken,
        'lastActiveAt': now,
        'createdAt': now,
      });
    } else {
      await ref.update({
        'deviceName': deviceName,
        if (fcmToken != null) 'fcmToken': fcmToken,
        'lastActiveAt': now,
      });
    }
  }

  Future<void> setPresence(bool isOnline) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final ref = _db.collection('users').doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists) return;
    await ref.update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> signOut() async {
    await setPresence(false);
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final userRef = _db.collection('users').doc(user.uid);
    final doc = await userRef.get();
    final username = doc.data()?['username'] as String?;

    final batch = _db.batch();
    batch.delete(userRef.collection('private').doc('info'));
    if (username != null && username.isNotEmpty) {
      batch.delete(_db.collection('usernames').doc(username));
    }
    batch.delete(userRef);
    await batch.commit();
    await user.delete();
  }
}

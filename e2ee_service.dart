import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// سرویس واقعی رمزنگاری سرتاسری (End-to-End Encryption) برای پیام‌های خصوصی کیهان
/// الگوریتم:
/// 1) تولید جفت کلید X25519 روی دستگاه و ذخیره امن کلید خصوصی در Keystore/Keychain (FlutterSecureStorage)
/// 2) محاسبه کلید مشترک با X25519 + HKDF-SHA256 بین فرستنده و گیرنده
/// 3) رمزنگاری پیام با AES-GCM-256 و Nonce تصادفی ۹۶ بیتی
class E2eeService {
  static const _privateKeyStorageKey = 'keyhan_e2ee_x25519_private_v1';
  static const _publicKeyStorageKey = 'keyhan_e2ee_x25519_public_v1';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  final X25519 _x25519 = X25519();
  final AesGcm _aesGcm = AesGcm.with256bits();
  final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  /// دریافت یا تولید جفت کلید دائمی X25519 کاربر
  Future<String> ensureIdentityKeyPair() async {
    final existingPublic = await _secureStorage.read(key: _publicKeyStorageKey);
    final existingPrivate = await _secureStorage.read(key: _privateKeyStorageKey);
    if (existingPublic != null && existingPrivate != null) {
      return existingPublic;
    }

    final keyPair = await _x25519.newKeyPair();
    final privateBytes = await keyPair.extractPrivateKeyBytes();
    final publicKey = await keyPair.extractPublicKey();

    final privB64 = base64Encode(privateBytes);
    final pubB64 = base64Encode(publicKey.bytes);

    await _secureStorage.write(key: _privateKeyStorageKey, value: privB64);
    await _secureStorage.write(key: _publicKeyStorageKey, value: pubB64);
    return pubB64;
  }

  Future<SimpleKeyPair?> _loadLocalKeyPair() async {
    final privB64 = await _secureStorage.read(key: _privateKeyStorageKey);
    final pubB64 = await _secureStorage.read(key: _publicKeyStorageKey);
    if (privB64 == null || pubB64 == null) return null;

    final privBytes = base64Decode(privB64);
    final pubBytes = base64Decode(pubB64);
    return SimpleKeyPairData(
      privBytes,
      publicKey: SimplePublicKey(pubBytes, type: KeyPairType.x25519),
      type: KeyPairType.x25519,
    );
  }

  Future<SecretKey> _deriveSharedKey({
    required SimpleKeyPair myKeyPair,
    required String peerPublicKeyBase64,
    required String chatId,
  }) async {
    final peerPublicKey = SimplePublicKey(
      base64Decode(peerPublicKeyBase64),
      type: KeyPairType.x25519,
    );
    final sharedSecret = await _x25519.sharedSecretKey(
      keyPair: myKeyPair,
      remotePublicKey: peerPublicKey,
    );
    return _hkdf.deriveKey(
      secretKey: sharedSecret,
      nonce: utf8.encode('KEYHAN_E2EE_V1_$chatId'),
      info: utf8.encode('keyhan-aes-gcm-256'),
    );
  }

  /// رمزنگاری پیام متنی برای گیرنده مشخص
  Future<Map<String, String>> encryptMessage({
    required String plaintext,
    required String peerPublicKeyBase64,
    required String chatId,
  }) async {
    await ensureIdentityKeyPair();
    final myKeyPair = await _loadLocalKeyPair();
    final myPublicB64 = await _secureStorage.read(key: _publicKeyStorageKey);
    if (myKeyPair == null || myPublicB64 == null) {
      throw StateError('E2EE identity key pair missing');
    }

    final symmetricKey = await _deriveSharedKey(
      myKeyPair: myKeyPair,
      peerPublicKeyBase64: peerPublicKeyBase64,
      chatId: chatId,
    );

    final random = Random.secure();
    final nonce = List<int>.generate(12, (_) => random.nextInt(256));
    final secretBox = await _aesGcm.encrypt(
      utf8.encode(plaintext),
      secretKey: symmetricKey,
      nonce: nonce,
    );

    // Combine cipherText + mac bytes into single payload
    final combined = <int>[...secretBox.cipherText, ...secretBox.mac.bytes];
    return {
      'ciphertext': base64Encode(combined),
      'nonce': base64Encode(nonce),
      'ephemeralPublicKey': myPublicB64,
    };
  }

  /// رمزگشایی پیام رمزنگاری‌شده
  Future<String> decryptMessage({
    required String ciphertextBase64,
    required String nonceBase64,
    required String peerPublicKeyBase64,
    required String chatId,
  }) async {
    try {
      final myKeyPair = await _loadLocalKeyPair();
      if (myKeyPair == null) return '🔒 کلید رمزگشایی در این دستگاه موجود نیست';

      final symmetricKey = await _deriveSharedKey(
        myKeyPair: myKeyPair,
        peerPublicKeyBase64: peerPublicKeyBase64,
        chatId: chatId,
      );

      final combined = base64Decode(ciphertextBase64);
      if (combined.length < 16) return '🔒 پیام نامعتبر';
      final cipherBytes = combined.sublist(0, combined.length - 16);
      final macBytes = combined.sublist(combined.length - 16);
      final nonce = base64Decode(nonceBase64);

      final secretBox = SecretBox(
        cipherBytes,
        nonce: nonce,
        mac: Mac(macBytes),
      );
      final clearBytes = await _aesGcm.decrypt(
        secretBox,
        secretKey: symmetricKey,
      );
      return utf8.decode(clearBytes);
    } catch (_) {
      return '🔒 پیام رمزنگاری‌شده (عدم تطابق کلید)';
    }
  }
}

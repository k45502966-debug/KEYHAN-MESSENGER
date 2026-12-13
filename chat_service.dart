import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../core/crypto/e2ee_service.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import 'firestore_instance.dart';

class ChatService {
  final FirebaseFirestore _db = keyhanFirestore;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final E2eeService _e2ee = E2eeService();
  final Uuid _uuid = const Uuid();

  String? get uid => _auth.currentUser?.uid;

  String buildDirectChatId(String uidA, String uidB) {
    final sorted = [uidA, uidB]..sort();
    return 'dm_${sorted[0]}_${sorted[1]}';
  }

  Stream<List<UserChatRef>> watchMyChats() {
    if (uid == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(uid)
        .collection('chatRefs')
        .where('ownerUid', isEqualTo: uid)
        .orderBy('updatedAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(UserChatRef.fromFirestore).toList());
  }

  Stream<List<MessageModel>> watchMessages(String chatId, {int limitCount = 80}) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(limitCount)
        .snapshots()
        .map((snap) => snap.docs.map(MessageModel.fromFirestore).toList());
  }

  Stream<bool> watchPeerTyping(String chatId, String myUid) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('typing')
        .snapshots()
        .map((snap) => snap.docs.any((d) {
              if (d.id == myUid) return false;
              final data = d.data();
              final isTyping = (data['isTyping'] as bool?) ?? false;
              final updated = (data['updatedAt'] as Timestamp?)?.toDate();
              if (!isTyping || updated == null) return false;
              return DateTime.now().difference(updated).inSeconds < 8;
            }));
  }

  Future<void> setTyping(String chatId, bool isTyping) async {
    if (uid == null) return;
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('typing')
        .doc(uid)
        .set({
      'uid': uid,
      'isTyping': isTyping,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> getOrCreateDirectChat(UserModel peer) async {
    final meUid = uid;
    if (meUid == null) throw StateError('Not signed in');
    final chatId = buildDirectChatId(meUid, peer.uid);
    final chatRef = _db.collection('chats').doc(chatId);
    final snap = await chatRef.get();

    if (!snap.exists) {
      final meDoc = await _db.collection('users').doc(meUid).get();
      final meName = (meDoc.data()?['displayName'] as String?) ?? 'کاربر کیهان';
      final mePhoto = (meDoc.data()?['photoUrl'] as String?) ?? '';
      final now = FieldValue.serverTimestamp();

      final batch = _db.batch();
      batch.set(chatRef, {
        'chatId': chatId,
        'type': 'direct',
        'title': peer.displayName,
        'photoUrl': peer.photoUrl,
        'createdBy': meUid,
        'memberCount': 2,
        'lastMessagePreview': '',
        'createdAt': now,
        'updatedAt': now,
      });

      batch.set(chatRef.collection('members').doc(meUid), {
        'uid': meUid,
        'role': 'owner',
        'addedBy': meUid,
        'joinedAt': now,
      });
      batch.set(chatRef.collection('members').doc(peer.uid), {
        'uid': peer.uid,
        'role': 'member',
        'addedBy': meUid,
        'joinedAt': now,
      });

      batch.set(
        _db.collection('users').doc(meUid).collection('chatRefs').doc(chatId),
        {
          'chatId': chatId,
          'ownerUid': meUid,
          'peerUid': peer.uid,
          'type': 'direct',
          'title': peer.displayName,
          'photoUrl': peer.photoUrl,
          'lastMessagePreview': '',
          'unreadCount': 0,
          'muted': false,
          'updatedAt': now,
        },
      );
      batch.set(
        _db.collection('users').doc(peer.uid).collection('chatRefs').doc(chatId),
        {
          'chatId': chatId,
          'ownerUid': peer.uid,
          'peerUid': meUid,
          'type': 'direct',
          'title': meName,
          'photoUrl': mePhoto,
          'lastMessagePreview': '',
          'unreadCount': 0,
          'muted': false,
          'updatedAt': now,
        },
      );

      await batch.commit();
    }
    return chatId;
  }

  Future<String> createGroup({
    required String title,
    String description = '',
    String photoUrl = '',
    required List<UserModel> initialMembers,
  }) async {
    final meUid = uid;
    if (meUid == null) throw StateError('Not signed in');
    final chatId = 'grp_${_uuid.v4().replaceAll('-', '')}';
    final inviteCode = _uuid.v4().replaceAll('-', '').substring(0, 12);
    final now = FieldValue.serverTimestamp();

    final batch = _db.batch();
    final chatRef = _db.collection('chats').doc(chatId);

    batch.set(chatRef, {
      'chatId': chatId,
      'type': 'group',
      'title': title.trim(),
      'description': description.trim(),
      'photoUrl': photoUrl,
      'inviteCode': inviteCode,
      'createdBy': meUid,
      'memberCount': initialMembers.length + 1,
      'lastMessagePreview': 'گروه ایجاد شد',
      'createdAt': now,
      'updatedAt': now,
    });

    batch.set(chatRef.collection('members').doc(meUid), {
      'uid': meUid,
      'role': 'owner',
      'addedBy': meUid,
      'joinedAt': now,
    });
    batch.set(
      _db.collection('users').doc(meUid).collection('chatRefs').doc(chatId),
      {
        'chatId': chatId,
        'ownerUid': meUid,
        'type': 'group',
        'title': title.trim(),
        'photoUrl': photoUrl,
        'lastMessagePreview': 'گروه ایجاد شد',
        'unreadCount': 0,
        'muted': false,
        'updatedAt': now,
      },
    );

    for (final member in initialMembers) {
      if (member.uid == meUid) continue;
      batch.set(chatRef.collection('members').doc(member.uid), {
        'uid': member.uid,
        'role': 'member',
        'addedBy': meUid,
        'joinedAt': now,
      });
      batch.set(
        _db.collection('users').doc(member.uid).collection('chatRefs').doc(chatId),
        {
          'chatId': chatId,
          'ownerUid': member.uid,
          'type': 'group',
          'title': title.trim(),
          'photoUrl': photoUrl,
          'lastMessagePreview': 'به گروه اضافه شدید',
          'unreadCount': 1,
          'muted': false,
          'updatedAt': now,
        },
      );
    }

    await batch.commit();

    await _db.collection('groupInvites').doc(inviteCode).set({
      'inviteCode': inviteCode,
      'chatId': chatId,
      'createdBy': meUid,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return chatId;
  }

  Future<void> addGroupMember(String chatId, UserModel user, ChatRoomModel room) async {
    final meUid = uid;
    if (meUid == null) return;
    final now = FieldValue.serverTimestamp();
    final batch = _db.batch();
    batch.set(_db.collection('chats').doc(chatId).collection('members').doc(user.uid), {
      'uid': user.uid,
      'role': 'member',
      'addedBy': meUid,
      'joinedAt': now,
    });
    batch.set(_db.collection('users').doc(user.uid).collection('chatRefs').doc(chatId), {
      'chatId': chatId,
      'ownerUid': user.uid,
      'type': 'group',
      'title': room.title,
      'photoUrl': room.photoUrl,
      'lastMessagePreview': 'به گروه اضافه شدید',
      'unreadCount': 1,
      'muted': false,
      'updatedAt': now,
    });
    batch.update(_db.collection('chats').doc(chatId), {
      'memberCount': FieldValue.increment(1),
      'updatedAt': now,
    });
    await batch.commit();
  }

  Future<void> removeGroupMember(String chatId, String targetUid) async {
    final now = FieldValue.serverTimestamp();
    final batch = _db.batch();
    batch.delete(_db.collection('chats').doc(chatId).collection('members').doc(targetUid));
    batch.update(_db.collection('chats').doc(chatId), {
      'memberCount': FieldValue.increment(-1),
      'updatedAt': now,
    });
    await batch.commit();
  }

  Future<String> joinGroupByInviteCode(String inviteCode) async {
    final callable = FirebaseFunctions.instance.httpsCallable('joinGroupByInvite');
    final result = await callable.call({'inviteCode': inviteCode.trim()});
    return (result.data['chatId'] as String?) ?? '';
  }

  Future<void> sendMessage({
    required String chatId,
    required String type, // 'text' | 'image' | 'video' | 'file' | 'voice' | 'sticker'
    String? plaintext,
    String? peerPublicKey,
    bool encrypt = false,
    String mediaUrl = '',
    String fileName = '',
    int fileSize = 0,
    int durationSec = 0,
    String? replyToId,
    String? replyPreview,
    String? forwardedFromId,
    String previewLabel = 'پیام جدید',
  }) async {
    final meUid = uid;
    if (meUid == null) return;

    final messageId = 'msg_${_uuid.v4().replaceAll('-', '')}';
    var ciphertext = '';
    var nonce = '';
    var ephemeralPublicKey = '';
    var isEncrypted = false;

    if (plaintext != null && plaintext.isNotEmpty) {
      if (encrypt && peerPublicKey != null && peerPublicKey.isNotEmpty) {
        final encrypted = await _e2ee.encryptMessage(
          plaintext: plaintext,
          peerPublicKeyBase64: peerPublicKey,
          chatId: chatId,
        );
        ciphertext = encrypted['ciphertext']!;
        nonce = encrypted['nonce']!;
        ephemeralPublicKey = encrypted['ephemeralPublicKey']!;
        isEncrypted = true;
      } else {
        ciphertext = base64Encode(utf8.encode(plaintext));
        isEncrypted = false;
      }
    }

    final now = FieldValue.serverTimestamp();
    final batch = _db.batch();

    final msgRef = _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId);

    batch.set(msgRef, {
      'messageId': messageId,
      'senderId': meUid,
      'type': type,
      if (ciphertext.isNotEmpty) 'ciphertext': ciphertext,
      if (nonce.isNotEmpty) 'nonce': nonce,
      if (ephemeralPublicKey.isNotEmpty) 'ephemeralPublicKey': ephemeralPublicKey,
      'isEncrypted': isEncrypted,
      if (mediaUrl.isNotEmpty) 'mediaUrl': mediaUrl,
      if (fileName.isNotEmpty) 'fileName': fileName,
      if (fileSize > 0) 'fileSize': fileSize,
      if (durationSec > 0) 'durationSec': durationSec,
      if (replyToId != null) 'replyToId': replyToId,
      if (replyPreview != null) 'replyPreview': replyPreview.substring(0, replyPreview.length > 180 ? 180 : replyPreview.length),
      if (forwardedFromId != null) 'forwardedFromId': forwardedFromId,
      'status': 'sent',
      'isEdited': false,
      'deletedForEveryone': false,
      'createdAt': now,
      'updatedAt': now,
    });

    final safePreview = isEncrypted ? '🔒 پیام رمزنگاری‌شده' : previewLabel;
    batch.update(_db.collection('chats').doc(chatId), {
      'lastMessagePreview': safePreview,
      'updatedAt': now,
    });

    final membersSnap = await _db
        .collection('chats')
        .doc(chatId)
        .collection('members')
        .get();

    for (final m in membersSnap.docs) {
      final memberUid = m.id;
      batch.update(
        _db.collection('users').doc(memberUid).collection('chatRefs').doc(chatId),
        {
          'lastMessagePreview': safePreview,
          'unreadCount': memberUid == meUid ? 0 : FieldValue.increment(1),
          'updatedAt': now,
        },
      );
    }

    await batch.commit();
  }

  Future<String> decodeMessageText(MessageModel msg, {String? peerPublicKey, required String chatId}) async {
    if (msg.deletedForEveryone) return '';
    if (msg.ciphertext.isEmpty) return '';
    if (msg.isEncrypted) {
      final keyToUse = (msg.senderId == uid ? peerPublicKey : msg.ephemeralPublicKey) ?? peerPublicKey;
      if (keyToUse == null || keyToUse.isEmpty) {
        return '🔒 کلید رمزگشایی در دسترس نیست';
      }
      return _e2ee.decryptMessage(
        ciphertextBase64: msg.ciphertext,
        nonceBase64: msg.nonce,
        peerPublicKeyBase64: keyToUse,
        chatId: chatId,
      );
    } else {
      try {
        return utf8.decode(base64Decode(msg.ciphertext));
      } catch (_) {
        return msg.ciphertext;
      }
    }
  }

  Future<void> editMessage({
    required String chatId,
    required String messageId,
    required String newText,
    String? peerPublicKey,
    required bool isEncrypted,
  }) async {
    String ciphertext;
    String nonce = '';
    String ephemeral = '';

    if (isEncrypted && peerPublicKey != null && peerPublicKey.isNotEmpty) {
      final enc = await _e2ee.encryptMessage(
        plaintext: newText,
        peerPublicKeyBase64: peerPublicKey,
        chatId: chatId,
      );
      ciphertext = enc['ciphertext']!;
      nonce = enc['nonce']!;
      ephemeral = enc['ephemeralPublicKey']!;
    } else {
      ciphertext = base64Encode(utf8.encode(newText));
    }

    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
      'ciphertext': ciphertext,
      if (nonce.isNotEmpty) 'nonce': nonce,
      if (ephemeral.isNotEmpty) 'ephemeralPublicKey': ephemeral,
      'isEdited': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMessageForEveryone(String chatId, String messageId) async {
    await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({
      'deletedForEveryone': true,
      'ciphertext': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markMessagesAsRead(String chatId) async {
    final meUid = uid;
    if (meUid == null) return;

    await _db
        .collection('users')
        .doc(meUid)
        .collection('chatRefs')
        .doc(chatId)
        .update({
      'unreadCount': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final unreadSnap = await _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('status', isNotEqualTo: 'read')
        .limit(30)
        .get();

    final batch = _db.batch();
    var count = 0;
    for (final doc in unreadSnap.docs) {
      if (doc.data()['senderId'] != meUid) {
        batch.update(doc.reference, {
          'status': 'read',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        count++;
      }
    }
    if (count > 0) {
      await batch.commit();
    }
  }

  Future<ChatRoomModel?> getChatRoom(String chatId) async {
    final doc = await _db.collection('chats').doc(chatId).get();
    return doc.exists ? ChatRoomModel.fromFirestore(doc) : null;
  }

  Stream<List<ChatMemberModel>> watchGroupMembers(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('members')
        .snapshots()
        .map((s) => s.docs.map(ChatMemberModel.fromFirestore).toList());
  }
}

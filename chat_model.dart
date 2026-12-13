import 'package:cloud_firestore/cloud_firestore.dart';

class UserChatRef {
  final String chatId;
  final String ownerUid;
  final String? peerUid;
  final String type; // 'direct' | 'group'
  final String title;
  final String photoUrl;
  final String lastMessagePreview;
  final int unreadCount;
  final bool muted;
  final DateTime updatedAt;

  const UserChatRef({
    required this.chatId,
    required this.ownerUid,
    this.peerUid,
    required this.type,
    required this.title,
    this.photoUrl = '',
    this.lastMessagePreview = '',
    this.unreadCount = 0,
    this.muted = false,
    required this.updatedAt,
  });

  bool get isGroup => type == 'group';

  factory UserChatRef.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return UserChatRef(
      chatId: (d['chatId'] as String?) ?? doc.id,
      ownerUid: (d['ownerUid'] as String?) ?? '',
      peerUid: d['peerUid'] as String?,
      type: (d['type'] as String?) ?? 'direct',
      title: (d['title'] as String?) ?? 'گفتگو',
      photoUrl: (d['photoUrl'] as String?) ?? '',
      lastMessagePreview: (d['lastMessagePreview'] as String?) ?? '',
      unreadCount: (d['unreadCount'] as num?)?.toInt() ?? 0,
      muted: (d['muted'] as bool?) ?? false,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class ChatRoomModel {
  final String chatId;
  final String type;
  final String title;
  final String description;
  final String photoUrl;
  final String? inviteCode;
  final String createdBy;
  final int memberCount;
  final String lastMessagePreview;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatRoomModel({
    required this.chatId,
    required this.type,
    required this.title,
    this.description = '',
    this.photoUrl = '',
    this.inviteCode,
    required this.createdBy,
    required this.memberCount,
    this.lastMessagePreview = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatRoomModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ChatRoomModel(
      chatId: (d['chatId'] as String?) ?? doc.id,
      type: (d['type'] as String?) ?? 'direct',
      title: (d['title'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      photoUrl: (d['photoUrl'] as String?) ?? '',
      inviteCode: d['inviteCode'] as String?,
      createdBy: (d['createdBy'] as String?) ?? '',
      memberCount: (d['memberCount'] as num?)?.toInt() ?? 1,
      lastMessagePreview: (d['lastMessagePreview'] as String?) ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class ChatMemberModel {
  final String uid;
  final String role; // 'owner' | 'admin' | 'member'
  final String addedBy;
  final DateTime joinedAt;

  const ChatMemberModel({
    required this.uid,
    required this.role,
    required this.addedBy,
    required this.joinedAt,
  });

  factory ChatMemberModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ChatMemberModel(
      uid: (d['uid'] as String?) ?? doc.id,
      role: (d['role'] as String?) ?? 'member',
      addedBy: (d['addedBy'] as String?) ?? '',
      joinedAt: (d['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

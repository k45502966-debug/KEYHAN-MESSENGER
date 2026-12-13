import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String senderId;
  final String type; // 'text' | 'image' | 'video' | 'file' | 'voice' | 'sticker' | 'system'
  final String ciphertext;
  final String nonce;
  final String ephemeralPublicKey;
  final bool isEncrypted;
  final String mediaUrl;
  final String fileName;
  final int fileSize;
  final int durationSec;
  final String? replyToId;
  final String? replyPreview;
  final String? forwardedFromId;
  final String status; // 'sent' | 'delivered' | 'read'
  final bool isEdited;
  final bool deletedForEveryone;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MessageModel({
    required this.messageId,
    required this.senderId,
    required this.type,
    this.ciphertext = '',
    this.nonce = '',
    this.ephemeralPublicKey = '',
    this.isEncrypted = false,
    this.mediaUrl = '',
    this.fileName = '',
    this.fileSize = 0,
    this.durationSec = 0,
    this.replyToId,
    this.replyPreview,
    this.forwardedFromId,
    this.status = 'sent',
    this.isEdited = false,
    this.deletedForEveryone = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return MessageModel(
      messageId: (d['messageId'] as String?) ?? doc.id,
      senderId: (d['senderId'] as String?) ?? '',
      type: (d['type'] as String?) ?? 'text',
      ciphertext: (d['ciphertext'] as String?) ?? '',
      nonce: (d['nonce'] as String?) ?? '',
      ephemeralPublicKey: (d['ephemeralPublicKey'] as String?) ?? '',
      isEncrypted: (d['isEncrypted'] as bool?) ?? false,
      mediaUrl: (d['mediaUrl'] as String?) ?? '',
      fileName: (d['fileName'] as String?) ?? '',
      fileSize: (d['fileSize'] as num?)?.toInt() ?? 0,
      durationSec: (d['durationSec'] as num?)?.toInt() ?? 0,
      replyToId: d['replyToId'] as String?,
      replyPreview: d['replyPreview'] as String?,
      forwardedFromId: d['forwardedFromId'] as String?,
      status: (d['status'] as String?) ?? 'sent',
      isEdited: (d['isEdited'] as bool?) ?? false,
      deletedForEveryone: (d['deletedForEveryone'] as bool?) ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

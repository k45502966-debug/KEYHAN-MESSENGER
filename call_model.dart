import 'package:cloud_firestore/cloud_firestore.dart';

class CallModel {
  final String callId;
  final String callerId;
  final String calleeId;
  final String chatId;
  final String type; // 'audio' | 'video'
  final String status; // 'ringing' | 'accepted' | 'rejected' | 'ended' | 'missed'
  final String? offerSdp;
  final String? offerType;
  final String? answerSdp;
  final String? answerType;
  final int durationSec;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CallModel({
    required this.callId,
    required this.callerId,
    required this.calleeId,
    required this.chatId,
    required this.type,
    required this.status,
    this.offerSdp,
    this.offerType,
    this.answerSdp,
    this.answerType,
    this.durationSec = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isVideo => type == 'video';

  factory CallModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return CallModel(
      callId: (d['callId'] as String?) ?? doc.id,
      callerId: (d['callerId'] as String?) ?? '',
      calleeId: (d['calleeId'] as String?) ?? '',
      chatId: (d['chatId'] as String?) ?? '',
      type: (d['type'] as String?) ?? 'audio',
      status: (d['status'] as String?) ?? 'ringing',
      offerSdp: d['offerSdp'] as String?,
      offerType: d['offerType'] as String?,
      answerSdp: d['answerSdp'] as String?,
      answerType: d['answerType'] as String?,
      durationSec: (d['durationSec'] as num?)?.toInt() ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

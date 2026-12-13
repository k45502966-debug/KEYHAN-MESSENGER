import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceModel {
  final String deviceId;
  final String uid;
  final String deviceName;
  final String platform;
  final String fcmToken;
  final DateTime lastActiveAt;
  final DateTime createdAt;

  const DeviceModel({
    required this.deviceId,
    required this.uid,
    required this.deviceName,
    required this.platform,
    this.fcmToken = '',
    required this.lastActiveAt,
    required this.createdAt,
  });

  factory DeviceModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return DeviceModel(
      deviceId: (d['deviceId'] as String?) ?? doc.id,
      uid: (d['uid'] as String?) ?? '',
      deviceName: (d['deviceName'] as String?) ?? 'Unknown Device',
      platform: (d['platform'] as String?) ?? 'android',
      fcmToken: (d['fcmToken'] as String?) ?? '',
      lastActiveAt: (d['lastActiveAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

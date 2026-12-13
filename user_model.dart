import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String username;
  final String displayName;
  final String bio;
  final String photoUrl;
  final String e2eePublicKey;
  final bool isOnline;
  final DateTime? lastSeen;
  final String privacyLastSeen;
  final String privacyPhoto;
  final bool readReceiptsEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.username,
    required this.displayName,
    this.bio = '',
    this.photoUrl = '',
    required this.e2eePublicKey,
    this.isOnline = false,
    this.lastSeen,
    this.privacyLastSeen = 'everyone',
    this.privacyPhoto = 'everyone',
    this.readReceiptsEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return UserModel(
      uid: (d['uid'] as String?) ?? doc.id,
      username: (d['username'] as String?) ?? '',
      displayName: (d['displayName'] as String?) ?? '',
      bio: (d['bio'] as String?) ?? '',
      photoUrl: (d['photoUrl'] as String?) ?? '',
      e2eePublicKey: (d['e2eePublicKey'] as String?) ?? '',
      isOnline: (d['isOnline'] as bool?) ?? false,
      lastSeen: (d['lastSeen'] as Timestamp?)?.toDate(),
      privacyLastSeen: (d['privacyLastSeen'] as String?) ?? 'everyone',
      privacyPhoto: (d['privacyPhoto'] as String?) ?? 'everyone',
      readReceiptsEnabled: (d['readReceiptsEnabled'] as bool?) ?? true,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'username': username,
        'displayName': displayName,
        'bio': bio,
        'photoUrl': photoUrl,
        'e2eePublicKey': e2eePublicKey,
        'isOnline': isOnline,
        'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : FieldValue.serverTimestamp(),
        'privacyLastSeen': privacyLastSeen,
        'privacyPhoto': privacyPhoto,
        'readReceiptsEnabled': readReceiptsEnabled,
      };
}

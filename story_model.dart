import 'package:cloud_firestore/cloud_firestore.dart';

class StoryModel {
  final String storyId;
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final String mediaUrl;
  final String mediaType; // 'image' | 'video' | 'text'
  final String caption;
  final String backgroundHex;
  final DateTime expiresAt;
  final DateTime createdAt;

  const StoryModel({
    required this.storyId,
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl = '',
    this.mediaUrl = '',
    required this.mediaType,
    this.caption = '',
    this.backgroundHex = '#1D4ED8',
    required this.expiresAt,
    required this.createdAt,
  });

  factory StoryModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return StoryModel(
      storyId: (d['storyId'] as String?) ?? doc.id,
      authorId: (d['authorId'] as String?) ?? '',
      authorName: (d['authorName'] as String?) ?? '',
      authorPhotoUrl: (d['authorPhotoUrl'] as String?) ?? '',
      mediaUrl: (d['mediaUrl'] as String?) ?? '',
      mediaType: (d['mediaType'] as String?) ?? 'text',
      caption: (d['caption'] as String?) ?? '',
      backgroundHex: (d['backgroundHex'] as String?) ?? '#1D4ED8',
      expiresAt: (d['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 24)),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

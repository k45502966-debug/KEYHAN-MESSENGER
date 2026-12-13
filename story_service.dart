import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/story_model.dart';
import 'firestore_instance.dart';

class StoryService {
  final FirebaseFirestore _db = keyhanFirestore;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Uuid _uuid = const Uuid();

  String? get uid => _auth.currentUser?.uid;

  Stream<List<StoryModel>> watchActiveStories() {
    return _db
        .collection('stories')
        .where('expiresAt', isGreaterThan: Timestamp.now())
        .orderBy('expiresAt', descending: false)
        .limit(60)
        .snapshots()
        .map((s) => s.docs.map(StoryModel.fromFirestore).toList());
  }

  Future<void> publishStory({
    required String authorName,
    String authorPhotoUrl = '',
    required String mediaType, // 'text' | 'image' | 'video'
    String mediaUrl = '',
    String caption = '',
    String backgroundHex = '#1D4ED8',
  }) async {
    final meUid = uid;
    if (meUid == null) return;
    final storyId = 'st_${_uuid.v4().replaceAll('-', '')}';
    final expires = Timestamp.fromDate(DateTime.now().add(const Duration(hours: 24)));

    await _db.collection('stories').doc(storyId).set({
      'storyId': storyId,
      'authorId': meUid,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'mediaType': mediaType,
      if (mediaUrl.isNotEmpty) 'mediaUrl': mediaUrl,
      if (caption.isNotEmpty) 'caption': caption,
      'backgroundHex': backgroundHex,
      'expiresAt': expires,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markViewed(String storyId) async {
    final meUid = uid;
    if (meUid == null) return;
    await _db
        .collection('stories')
        .doc(storyId)
        .collection('views')
        .doc(meUid)
        .set({
      'viewerId': meUid,
      'viewedAt': FieldValue.serverTimestamp(),
    });
  }
}

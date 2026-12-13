import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Uuid _uuid = const Uuid();

  Future<String> uploadAvatar(File file) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final ref = _storage.ref('avatars/$uid/avatar_${_uuid.v4()}.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }

  Future<String> uploadChatMedia({
    required String chatId,
    required File file,
    required String folder, // 'images' | 'videos' | 'voice' | 'files'
    required String contentType,
    String? extension,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final ext = extension ?? file.path.split('.').last;
    final name = '${folder}_${_uuid.v4()}.$ext';
    final ref = _storage.ref('chats/$chatId/$uid/$name');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: contentType),
    );
    return task.ref.getDownloadURL();
  }

  Future<String> uploadStoryMedia({
    required File file,
    required bool isVideo,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Not signed in');
    final ext = isVideo ? 'mp4' : 'jpg';
    final ref = _storage.ref('stories/$uid/story_${_uuid.v4()}.$ext');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: isVideo ? 'video/mp4' : 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }
}

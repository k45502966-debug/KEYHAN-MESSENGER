import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';

class CreateStoryScreen extends ConsumerStatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  ConsumerState<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends ConsumerState<CreateStoryScreen> {
  final _captionController = TextEditingController();
  File? _imageFile;
  bool _publishing = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final xfile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (xfile != null) setState(() => _imageFile = File(xfile.path));
  }

  Future<void> _publish() async {
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    if (profile == null) return;
    if (_imageFile == null && _captionController.text.trim().isEmpty) return;

    setState(() => _publishing = true);
    String mediaUrl = '';
    if (_imageFile != null) {
      mediaUrl = await StorageService().uploadStoryMedia(file: _imageFile!, isVideo: false);
    }

    await ref.read(storyServiceProvider).publishStory(
          authorName: profile.displayName,
          authorPhotoUrl: profile.photoUrl,
          mediaType: _imageFile != null ? 'image' : 'text',
          mediaUrl: mediaUrl,
          caption: _captionController.text.trim(),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('my_story'))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (_imageFile != null)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.file(_imageFile!, fit: BoxFit.cover, width: double.infinity),
                ),
              )
            else
              Expanded(
                child: Center(
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_rounded),
                    label: Text(l10n.tr('photo')),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _captionController,
              decoration: const InputDecoration(hintText: 'متن یا کپشن استوری ۲۴ ساعته...'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _publishing ? null : _publish,
              child: _publishing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('انتشار استوری'),
            ),
          ],
        ),
      ),
    );
  }
}

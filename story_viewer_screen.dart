import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/story_model.dart';
import '../../providers/app_providers.dart';

class StoryViewerScreen extends ConsumerStatefulWidget {
  final List<StoryModel> stories;

  const StoryViewerScreen({super.key, required this.stories});

  @override
  ConsumerState<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends ConsumerState<StoryViewerScreen> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _markAndSchedule();
  }

  void _markAndSchedule() {
    _timer?.cancel();
    if (widget.stories.isEmpty) return;
    ref.read(storyServiceProvider).markViewed(widget.stories[_index].storyId);
    _timer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      if (_index + 1 < widget.stories.length) {
        setState(() => _index++);
        _markAndSchedule();
      } else {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_index];
    final bgColor = Color(
      int.tryParse(story.backgroundHex.replaceFirst('#', '0xFF')) ?? 0xFF1D4ED8,
    );

    return Scaffold(
      backgroundColor: bgColor,
      body: GestureDetector(
        onTap: () {
          if (_index + 1 < widget.stories.length) {
            setState(() => _index++);
            _markAndSchedule();
          } else {
            Navigator.of(context).pop();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (story.mediaType == 'image' && story.mediaUrl.isNotEmpty)
              CachedNetworkImage(imageUrl: story.mediaUrl, fit: BoxFit.cover)
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    story.caption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        widget.stories.length,
                        (i) => Expanded(
                          child: Container(
                            height: 3,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            color: i <= _index ? Colors.white : Colors.white30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          story.authorName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (story.mediaType == 'image' && story.caption.isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(story.caption, style: const TextStyle(color: Colors.white)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

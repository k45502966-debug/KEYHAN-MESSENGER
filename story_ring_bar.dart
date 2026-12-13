import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/keyhan_colors.dart';
import '../models/story_model.dart';

class StoryRingBar extends StatelessWidget {
  final List<StoryModel> stories;
  final VoidCallback onAddStory;
  final void Function(List<StoryModel> authorStories) onOpenStory;

  const StoryRingBar({
    super.key,
    required this.stories,
    required this.onAddStory,
    required this.onOpenStory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grouped = <String, List<StoryModel>>{};
    for (final s in stories) {
      grouped.putIfAbsent(s.authorId, () => []).add(s);
    }
    final groups = grouped.values.toList();

    return SizedBox(
      height: 102,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: groups.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          if (index == 0) {
            return GestureDetector(
              onTap: onAddStory,
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: KeyhanColors.brandGradient,
                    ),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tr('my_story'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          }

          final authorStories = groups[index - 1];
          final first = authorStories.first;
          return GestureDetector(
            onTap: () => onOpenStory(authorStories),
            child: SizedBox(
              width: 64,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: KeyhanColors.brandGradient,
                    ),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: KeyhanColors.midnightSlate,
                      backgroundImage: first.authorPhotoUrl.isNotEmpty
                          ? CachedNetworkImageProvider(first.authorPhotoUrl)
                          : null,
                      child: first.authorPhotoUrl.isEmpty
                          ? Text(
                              first.authorName.isNotEmpty ? first.authorName[0] : 'K',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    first.authorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

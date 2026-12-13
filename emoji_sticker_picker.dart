import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/config/app_constants.dart';
import '../core/localization/app_localizations.dart';

class EmojiStickerPicker extends StatefulWidget {
  final void Function(String emoji) onEmojiSelected;
  final void Function(String stickerId) onStickerSelected;

  const EmojiStickerPicker({
    super.key,
    required this.onEmojiSelected,
    required this.onStickerSelected,
  });

  @override
  State<EmojiStickerPicker> createState() => _EmojiStickerPickerState();
}

class _EmojiStickerPickerState extends State<EmojiStickerPicker> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _tab = 0),
                  child: Text(l10n.isFa ? 'ایموجی' : 'Emoji'),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _tab = 1),
                  child: Text(l10n.tr('sticker')),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          Expanded(
            child: _tab == 0
                ? GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 8,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemCount: AppConstants.quickEmojis.length,
                    itemBuilder: (_, i) {
                      final emoji = AppConstants.quickEmojis[i];
                      return InkWell(
                        onTap: () => widget.onEmojiSelected(emoji),
                        child: Center(
                          child: Text(emoji, style: const TextStyle(fontSize: 24)),
                        ),
                      );
                    },
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: AppConstants.stickerPack.length,
                    itemBuilder: (_, i) {
                      final sticker = AppConstants.stickerPack[i];
                      return InkWell(
                        onTap: () => widget.onStickerSelected(sticker['id']!),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(sticker['asset']!, width: 56, height: 56),
                            const SizedBox(height: 4),
                            Text(
                              sticker['label']!,
                              style: const TextStyle(fontSize: 10),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

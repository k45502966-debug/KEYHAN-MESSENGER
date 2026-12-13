import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio/just_audio.dart';
import '../core/config/app_constants.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/keyhan_colors.dart';
import '../core/utils/date_formatter.dart';
import '../models/message_model.dart';

class MessageBubble extends StatefulWidget {
  final MessageModel message;
  final String decodedText;
  final bool isMe;
  final VoidCallback onReply;
  final VoidCallback onForward;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MessageBubble({
    super.key,
    required this.message,
    required this.decodedText,
    required this.isMe,
    required this.onReply,
    required this.onForward,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  AudioPlayer? _audioPlayer;
  bool _isPlaying = false;

  @override
  void dispose() {
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    if (widget.message.mediaUrl.isEmpty) return;
    _audioPlayer ??= AudioPlayer();
    if (_isPlaying) {
      await _audioPlayer!.pause();
      setState(() => _isPlaying = false);
    } else {
      await _audioPlayer!.setUrl(widget.message.mediaUrl);
      setState(() => _isPlaying = true);
      _audioPlayer!.play();
      _audioPlayer!.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed && mounted) {
          setState(() => _isPlaying = false);
        }
      });
    }
  }

  void _showActions(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply_rounded),
              title: Text(l10n.tr('reply')),
              onTap: () {
                Navigator.pop(ctx);
                widget.onReply();
              },
            ),
            ListTile(
              leading: const Icon(Icons.forward_rounded),
              title: Text(l10n.tr('forward')),
              onTap: () {
                Navigator.pop(ctx);
                widget.onForward();
              },
            ),
            if (widget.onEdit != null)
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: Text(l10n.tr('edit')),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onEdit!();
                },
              ),
            if (widget.onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: KeyhanColors.dangerRed),
                title: Text(
                  l10n.tr('delete_for_everyone'),
                  style: const TextStyle(color: KeyhanColors.dangerRed),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  widget.onDelete!();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final msg = widget.message;

    final bubbleDecoration = msg.type == 'sticker'
        ? null
        : BoxDecoration(
            gradient: widget.isMe ? KeyhanColors.brandGradient : null,
            color: widget.isMe
                ? null
                : (isDark ? KeyhanColors.midnightSlate : KeyhanColors.crispWhite),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(widget.isMe ? 18 : 4),
              bottomRight: Radius.circular(widget.isMe ? 4 : 18),
            ),
            border: widget.isMe
                ? null
                : Border.all(
                    color: isDark
                        ? KeyhanColors.slateBorderDark
                        : KeyhanColors.slateBorderLight,
                  ),
          );

    final textColor = widget.isMe
        ? KeyhanColors.crispWhite
        : (isDark ? KeyhanColors.crispWhite : KeyhanColors.deepNavy);

    return Align(
      alignment: widget.isMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: GestureDetector(
        onLongPress: msg.deletedForEveryone ? null : () => _showActions(context),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.76,
          ),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          padding: msg.type == 'sticker'
              ? const EdgeInsets.all(4)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: bubbleDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (msg.forwardedFromId != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.forward_rounded, size: 13, color: textColor.withValues(alpha: 0.75)),
                      const SizedBox(width: 4),
                      Text(
                        l10n.tr('forward'),
                        style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.75)),
                      ),
                    ],
                  ),
                ),
              if (msg.replyPreview != null && msg.replyPreview!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    msg.replyPreview!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: textColor.withValues(alpha: 0.9)),
                  ),
                ),
              if (msg.deletedForEveryone)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.block_rounded, size: 15, color: textColor.withValues(alpha: 0.65)),
                    const SizedBox(width: 6),
                    Text(
                      l10n.tr('deleted_message'),
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: textColor.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                )
              else ...[
                if (msg.type == 'image' && msg.mediaUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: msg.mediaUrl,
                      width: 220,
                      fit: BoxFit.cover,
                    ),
                  ),
                if (msg.type == 'video' && msg.mediaUrl.isNotEmpty)
                  Container(
                    width: 220,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            msg.fileName.isNotEmpty ? msg.fileName : l10n.tr('video'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (msg.type == 'voice')
                  InkWell(
                    onTap: _toggleVoice,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                          color: textColor,
                          size: 34,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${l10n.tr('voice_message')} · ${DateFormatter.formatDuration(msg.durationSec)}',
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                if (msg.type == 'file')
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.insert_drive_file_rounded, color: textColor, size: 28),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.fileName.isNotEmpty ? msg.fileName : l10n.tr('file'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${(msg.fileSize / 1024).toStringAsFixed(1)} KB',
                              style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.75)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (msg.type == 'sticker')
                  Builder(builder: (_) {
                    final sticker = AppConstants.stickerPack.firstWhere(
                      (s) => s['id'] == widget.decodedText,
                      orElse: () => AppConstants.stickerPack.first,
                    );
                    return SvgPicture.asset(sticker['asset']!, width: 110, height: 110);
                  }),
                if (widget.decodedText.isNotEmpty && msg.type != 'sticker')
                  Padding(
                    padding: EdgeInsets.only(top: msg.mediaUrl.isNotEmpty ? 8 : 0),
                    child: Text(
                      widget.decodedText,
                      style: TextStyle(color: textColor, fontSize: 15, height: 1.45),
                    ),
                  ),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (msg.isEncrypted)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 11,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  if (msg.isEdited)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Text(
                        l10n.tr('edited'),
                        style: TextStyle(fontSize: 10, color: textColor.withValues(alpha: 0.7)),
                      ),
                    ),
                  Text(
                    DateFormatter.formatMessageTime(msg.createdAt),
                    style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.75)),
                  ),
                  if (widget.isMe) ...[
                    const SizedBox(width: 4),
                    Icon(
                      msg.status == 'sent' ? Icons.done_rounded : Icons.done_all_rounded,
                      size: 15,
                      color: msg.status == 'read'
                          ? KeyhanColors.readReceiptBlue
                          : textColor.withValues(alpha: 0.75),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

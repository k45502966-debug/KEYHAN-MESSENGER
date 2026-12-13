import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../../services/storage_service.dart';
import '../../widgets/emoji_sticker_picker.dart';
import '../../widgets/message_bubble.dart';
import '../../widgets/voice_recorder_bar.dart';
import '../call/call_screen.dart';
import 'group_info_screen.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String title;
  final String photoUrl;
  final String? peerUid;
  final bool isGroup;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.title,
    this.photoUrl = '',
    this.peerUid,
    required this.isGroup,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputController = TextEditingController();
  final _storage = StorageService();
  Timer? _typingTimer;
  bool _showEmoji = false;
  bool _isBlocked = false;

  MessageModel? _replyTarget;
  String? _replyPreviewText;
  MessageModel? _editingMessage;

  @override
  void initState() {
    super.initState();
    ref.read(chatServiceProvider).markMessagesAsRead(widget.chatId);
    _checkBlockStatus();
  }

  Future<void> _checkBlockStatus() async {
    if (widget.peerUid == null) return;
    final blocked = await ref.read(firestoreServiceProvider).isBlockedByMe(widget.peerUid!);
    if (mounted) setState(() => _isBlocked = blocked);
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    ref.read(chatServiceProvider).setTyping(widget.chatId, false);
    _inputController.dispose();
    super.dispose();
  }

  void _onTextChanged(String val) {
    final chatService = ref.read(chatServiceProvider);
    chatService.setTyping(widget.chatId, val.isNotEmpty);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 3), () {
      chatService.setTyping(widget.chatId, false);
    });
  }

  Future<void> _sendText(UserModel? peer) async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isBlocked) return;
    _inputController.clear();
    final chatService = ref.read(chatServiceProvider);
    await chatService.setTyping(widget.chatId, false);

    if (_editingMessage != null) {
      await chatService.editMessage(
        chatId: widget.chatId,
        messageId: _editingMessage!.messageId,
        newText: text,
        peerPublicKey: peer?.e2eePublicKey,
        isEncrypted: _editingMessage!.isEncrypted,
      );
      setState(() => _editingMessage = null);
      return;
    }

    await chatService.sendMessage(
      chatId: widget.chatId,
      type: 'text',
      plaintext: text,
      peerPublicKey: peer?.e2eePublicKey,
      encrypt: !widget.isGroup && peer != null && peer.e2eePublicKey.isNotEmpty,
      replyToId: _replyTarget?.messageId,
      replyPreview: _replyPreviewText,
      previewLabel: text,
    );

    setState(() {
      _replyTarget = null;
      _replyPreviewText = null;
    });
  }

  Future<void> _sendMedia(String kind, UserModel? peer) async {
    if (_isBlocked) return;
    final picker = ImagePicker();
    if (kind == 'image') {
      final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82);
      if (xfile == null) return;
      final url = await _storage.uploadChatMedia(
        chatId: widget.chatId,
        file: File(xfile.path),
        folder: 'images',
        contentType: 'image/jpeg',
      );
      await ref.read(chatServiceProvider).sendMessage(
            chatId: widget.chatId,
            type: 'image',
            mediaUrl: url,
            previewLabel: '📷 عکس',
          );
    } else if (kind == 'video') {
      final xfile = await picker.pickVideo(source: ImageSource.gallery);
      if (xfile == null) return;
      final file = File(xfile.path);
      final url = await _storage.uploadChatMedia(
        chatId: widget.chatId,
        file: file,
        folder: 'videos',
        contentType: 'video/mp4',
      );
      await ref.read(chatServiceProvider).sendMessage(
            chatId: widget.chatId,
            type: 'video',
            mediaUrl: url,
            fileName: xfile.name,
            fileSize: await file.length(),
            previewLabel: '🎬 ویدیو',
          );
    } else if (kind == 'file') {
      final res = await FilePicker.platform.pickFiles();
      if (res == null || res.files.single.path == null) return;
      final file = File(res.files.single.path!);
      final url = await _storage.uploadChatMedia(
        chatId: widget.chatId,
        file: file,
        folder: 'files',
        contentType: 'application/octet-stream',
        extension: res.files.single.extension ?? 'bin',
      );
      await ref.read(chatServiceProvider).sendMessage(
            chatId: widget.chatId,
            type: 'file',
            mediaUrl: url,
            fileName: res.files.single.name,
            fileSize: res.files.single.size,
            previewLabel: '📎 ${res.files.single.name}',
          );
    }
  }

  Future<void> _sendVoice(File audioFile, int durationSec) async {
    final url = await _storage.uploadChatMedia(
      chatId: widget.chatId,
      file: audioFile,
      folder: 'voice',
      contentType: 'audio/mp4',
      extension: 'm4a',
    );
    await ref.read(chatServiceProvider).sendMessage(
          chatId: widget.chatId,
          type: 'voice',
          mediaUrl: url,
          durationSec: durationSec,
          previewLabel: '🎤 پیام صوتی',
        );
  }

  Future<void> _forwardDialog(String text) async {
    final chats = ref.read(myChatsProvider).valueOrNull ?? [];
    if (chats.isEmpty) return;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: chats
            .map(
              (c) => ListTile(
                title: Text(c.title),
                onTap: () async {
                  Navigator.pop(ctx);
                  await ref.read(chatServiceProvider).sendMessage(
                        chatId: c.chatId,
                        type: 'text',
                        plaintext: text,
                        forwardedFromId: widget.chatId,
                        previewLabel: text,
                      );
                },
              ),
            )
            .toList(),
      ),
    );
  }

  void _startCall(bool isVideo) {
    if (widget.peerUid == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CallScreen(
          chatId: widget.chatId,
          peerUid: widget.peerUid!,
          peerName: widget.title,
          peerPhoto: widget.photoUrl,
          isVideo: isVideo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chatService = ref.watch(chatServiceProvider);
    final myUid = chatService.uid ?? '';

    return StreamBuilder<UserModel?>(
      stream: widget.peerUid != null
          ? ref.watch(firestoreServiceProvider).watchUser(widget.peerUid!)
          : const Stream.empty(),
      builder: (context, peerSnap) {
        final peer = peerSnap.data;

        return Scaffold(
          appBar: AppBar(
            title: GestureDetector(
              onTap: widget.isGroup
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => GroupInfoScreen(chatId: widget.chatId),
                        ),
                      );
                    }
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: const TextStyle(fontSize: 16)),
                  StreamBuilder<bool>(
                    stream: chatService.watchPeerTyping(widget.chatId, myUid),
                    builder: (_, typingSnap) {
                      if (typingSnap.data == true) {
                        return Text(
                          l10n.tr('typing'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: KeyhanColors.electricBlue,
                          ),
                        );
                      }
                      if (peer != null) {
                        return Text(
                          peer.isOnline
                              ? l10n.tr('online')
                              : '${l10n.tr('last_seen')} ${DateFormatter.formatLastSeen(peer.lastSeen, isFa: l10n.isFa)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      return Text(
                        widget.isGroup ? l10n.tr('invite_link') : '',
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    },
                  ),
                ],
              ),
            ),
            actions: [
              if (!widget.isGroup && widget.peerUid != null) ...[
                IconButton(
                  icon: const Icon(Icons.call_rounded),
                  onPressed: () => _startCall(false),
                ),
                IconButton(
                  icon: const Icon(Icons.videocam_rounded),
                  onPressed: () => _startCall(true),
                ),
                PopupMenuButton<String>(
                  onSelected: (val) async {
                    if (val == 'block') {
                      final fs = ref.read(firestoreServiceProvider);
                      if (_isBlocked) {
                        await fs.unblockUser(widget.peerUid!);
                      } else {
                        await fs.blockUser(widget.peerUid!);
                      }
                      await _checkBlockStatus();
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(_isBlocked ? l10n.tr('unblock_user') : l10n.tr('block_user')),
                    ),
                  ],
                ),
              ],
              if (widget.isGroup)
                IconButton(
                  icon: const Icon(Icons.info_outline_rounded),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => GroupInfoScreen(chatId: widget.chatId),
                      ),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              if (!widget.isGroup)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  color: KeyhanColors.cosmicBlue.withValues(alpha: 0.12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.verified_user_rounded, size: 14, color: KeyhanColors.electricBlue),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.tr('e2ee_banner'),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: StreamBuilder<List<MessageModel>>(
                  stream: chatService.watchMessages(widget.chatId),
                  builder: (context, snap) {
                    final messages = snap.data ?? [];
                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      itemCount: messages.length,
                      itemBuilder: (_, i) {
                        final msg = messages[i];
                        final isMe = msg.senderId == myUid;
                        return FutureBuilder<String>(
                          future: chatService.decodeMessageText(
                            msg,
                            peerPublicKey: peer?.e2eePublicKey,
                            chatId: widget.chatId,
                          ),
                          builder: (_, textSnap) {
                            final decoded = textSnap.data ?? '';
                            return MessageBubble(
                              message: msg,
                              decodedText: decoded,
                              isMe: isMe,
                              onReply: () {
                                setState(() {
                                  _replyTarget = msg;
                                  _replyPreviewText = decoded.isNotEmpty ? decoded : msg.type;
                                });
                              },
                              onForward: () => _forwardDialog(decoded),
                              onEdit: isMe && msg.type == 'text'
                                  ? () {
                                      setState(() {
                                        _editingMessage = msg;
                                        _inputController.text = decoded;
                                      });
                                    }
                                  : null,
                              onDelete: isMe
                                  ? () => chatService.deleteMessageForEveryone(
                                        widget.chatId,
                                        msg.messageId,
                                      )
                                  : null,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              if (_replyTarget != null || _editingMessage != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  color: Theme.of(context).cardColor,
                  child: Row(
                    children: [
                      Icon(
                        _editingMessage != null ? Icons.edit_rounded : Icons.reply_rounded,
                        size: 18,
                        color: KeyhanColors.electricBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _editingMessage != null ? l10n.tr('edit') : (_replyPreviewText ?? ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => setState(() {
                          _replyTarget = null;
                          _replyPreviewText = null;
                          _editingMessage = null;
                        }),
                      ),
                    ],
                  ),
                ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          _showEmoji ? Icons.keyboard_rounded : Icons.emoji_emotions_outlined,
                        ),
                        onPressed: () => setState(() => _showEmoji = !_showEmoji),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.attach_file_rounded),
                        onSelected: (k) => _sendMedia(k, peer),
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'image', child: Text(l10n.tr('photo'))),
                          PopupMenuItem(value: 'video', child: Text(l10n.tr('video'))),
                          PopupMenuItem(value: 'file', child: Text(l10n.tr('file'))),
                        ],
                      ),
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          onChanged: _onTextChanged,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: _isBlocked
                                ? l10n.tr('blocked_users')
                                : l10n.tr('type_message'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      VoiceRecorderButton(onVoiceRecorded: _sendVoice),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: KeyhanColors.cosmicBlue,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.send_rounded),
                        onPressed: () => _sendText(peer),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showEmoji)
                EmojiStickerPicker(
                  onEmojiSelected: (e) {
                    _inputController.text += e;
                  },
                  onStickerSelected: (stickerId) async {
                    await chatService.sendMessage(
                      chatId: widget.chatId,
                      type: 'sticker',
                      plaintext: stickerId,
                      previewLabel: '✨ استیکر',
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

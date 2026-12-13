import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/config/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';

class GroupInfoScreen extends ConsumerWidget {
  final String chatId;

  const GroupInfoScreen({super.key, required this.chatId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chatService = ref.watch(chatServiceProvider);
    final fs = ref.watch(firestoreServiceProvider);
    final myUid = chatService.uid ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('add_members'))),
      body: FutureBuilder<ChatRoomModel?>(
        future: chatService.getChatRoom(chatId),
        builder: (context, roomSnap) {
          final room = roomSnap.data;
          if (room == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final inviteUrl = '${AppConstants.inviteBaseUrl}/${room.inviteCode ?? ''}';

          return Column(
            children: [
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.groups_rounded)),
                title: Text(room.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(room.description.isNotEmpty ? room.description : '${room.memberCount} عضو'),
              ),
              if (room.inviteCode != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.link_rounded),
                      title: Text(l10n.tr('invite_link')),
                      subtitle: Text(inviteUrl, maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy_rounded),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: inviteUrl));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('لینک دعوت کپی شد')),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.share_rounded),
                            onPressed: () => Share.share(inviteUrl),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const Divider(),
              Expanded(
                child: StreamBuilder<List<ChatMemberModel>>(
                  stream: chatService.watchGroupMembers(chatId),
                  builder: (_, membersSnap) {
                    final members = membersSnap.data ?? [];
                    final amAdmin = members.any(
                      (m) => m.uid == myUid && (m.role == 'owner' || m.role == 'admin'),
                    );
                    return ListView.builder(
                      itemCount: members.length,
                      itemBuilder: (_, i) {
                        final member = members[i];
                        return FutureBuilder<UserModel?>(
                          future: fs.getUser(member.uid),
                          builder: (_, uSnap) {
                            final u = uSnap.data;
                            return ListTile(
                              title: Text(u?.displayName ?? member.uid),
                              subtitle: Text('${member.role} · @${u?.username ?? ''}'),
                              trailing: amAdmin && member.uid != myUid && member.role != 'owner'
                                  ? IconButton(
                                      icon: const Icon(Icons.person_remove_rounded),
                                      onPressed: () => chatService.removeGroupMember(chatId, member.uid),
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
            ],
          );
        },
      ),
    );
  }
}

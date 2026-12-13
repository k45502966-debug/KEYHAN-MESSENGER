import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../chat/chat_screen.dart';
import '../home/search_users_screen.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tr('contacts')),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_search_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchUsersScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fs.watchContacts(),
        builder: (_, snap) {
          final contacts = snap.data ?? [];
          if (contacts.isEmpty) {
            return Center(child: Text(l10n.tr('search_users')));
          }
          return ListView.separated(
            itemCount: contacts.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = contacts[i];
              final contactUid = c['contactUid'] as String;
              final alias = c['aliasName'] as String;
              return FutureBuilder<UserModel?>(
                future: fs.getUser(contactUid),
                builder: (_, uSnap) {
                  final user = uSnap.data;
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_rounded)),
                    title: Text(alias),
                    subtitle: Text(user != null ? '@${user.username}' : contactUid),
                    onTap: user == null
                        ? null
                        : () async {
                            final chatId =
                                await ref.read(chatServiceProvider).getOrCreateDirectChat(user);
                            if (context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    chatId: chatId,
                                    title: user.displayName,
                                    photoUrl: user.photoUrl,
                                    peerUid: user.uid,
                                    isGroup: false,
                                  ),
                                ),
                              );
                            }
                          },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

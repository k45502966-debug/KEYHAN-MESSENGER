import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../chat/chat_screen.dart';

class SearchUsersScreen extends ConsumerStatefulWidget {
  const SearchUsersScreen({super.key});

  @override
  ConsumerState<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends ConsumerState<SearchUsersScreen> {
  final _searchController = TextEditingController();
  List<UserModel> _results = [];
  bool _loading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onSearch(String q) async {
    if (q.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    final users = await ref.read(firestoreServiceProvider).searchUsersByUsername(q);
    if (mounted) {
      setState(() {
        _results = users;
        _loading = false;
      });
    }
  }

  Future<void> _openChat(UserModel user) async {
    final chatId = await ref.read(chatServiceProvider).getOrCreateDirectChat(user);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: _onSearch,
          decoration: InputDecoration(
            hintText: l10n.tr('search_hint'),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final user = _results[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: KeyhanColors.cosmicBlue,
                    backgroundImage: user.photoUrl.isNotEmpty
                        ? CachedNetworkImageProvider(user.photoUrl)
                        : null,
                    child: user.photoUrl.isEmpty
                        ? Text(user.displayName.isNotEmpty ? user.displayName[0] : 'K',
                            style: const TextStyle(color: Colors.white))
                        : null,
                  ),
                  title: Text(user.displayName),
                  subtitle: Text('@${user.username}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    onPressed: () async {
                      await ref.read(firestoreServiceProvider).addContact(
                            contactUid: user.uid,
                            aliasName: user.displayName,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('به مخاطبین اضافه شد')),
                        );
                      }
                    },
                  ),
                  onTap: () => _openChat(user),
                );
              },
            ),
    );
  }
}

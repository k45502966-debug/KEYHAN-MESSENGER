import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import 'chat_screen.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _searchController = TextEditingController();
  final List<UserModel> _selected = [];
  List<UserModel> _searchResults = [];
  bool _creating = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    final res = await ref.read(firestoreServiceProvider).searchUsersByUsername(q);
    if (mounted) setState(() => _searchResults = res);
  }

  Future<void> _create() async {
    if (_titleController.text.trim().isEmpty) return;
    setState(() => _creating = true);
    final chatId = await ref.read(chatServiceProvider).createGroup(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          initialMembers: _selected,
        );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId,
          title: _titleController.text.trim(),
          isGroup: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('new_group'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: l10n.tr('group_name')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              decoration: InputDecoration(labelText: l10n.tr('group_desc')),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                labelText: l10n.tr('add_members'),
                hintText: l10n.tr('search_hint'),
              ),
            ),
            if (_selected.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _selected
                    .map(
                      (u) => Chip(
                        label: Text(u.displayName),
                        onDeleted: () => setState(() => _selected.removeWhere((x) => x.uid == u.uid)),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (_, i) {
                  final u = _searchResults[i];
                  final added = _selected.any((x) => x.uid == u.uid);
                  return ListTile(
                    title: Text(u.displayName),
                    subtitle: Text('@${u.username}'),
                    trailing: Icon(added ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded),
                    onTap: () {
                      setState(() {
                        if (added) {
                          _selected.removeWhere((x) => x.uid == u.uid);
                        } else {
                          _selected.add(u);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: _creating ? null : _create,
              child: _creating
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(l10n.tr('new_group')),
            ),
          ],
        ),
      ),
    );
  }
}

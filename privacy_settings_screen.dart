import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/app_providers.dart';

class PrivacySettingsScreen extends ConsumerStatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  ConsumerState<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends ConsumerState<PrivacySettingsScreen> {
  String _lastSeen = 'everyone';
  String _photo = 'everyone';
  bool _readReceipts = true;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProfileProvider).valueOrNull;
    if (user != null) {
      _lastSeen = user.privacyLastSeen;
      _photo = user.privacyPhoto;
      _readReceipts = user.readReceiptsEnabled;
    }
  }

  Future<void> _save() async {
    await ref.read(firestoreServiceProvider).updatePrivacySettings(
          privacyLastSeen: _lastSeen,
          privacyPhoto: _photo,
          readReceiptsEnabled: _readReceipts,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تنظیمات حریم خصوصی ذخیره شد')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blockedStream = ref.watch(firestoreServiceProvider).watchBlockedUserIds();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('privacy_settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _lastSeen,
            decoration: const InputDecoration(labelText: 'نمایش آخرین بازدید'),
            items: const [
              DropdownMenuItem(value: 'everyone', child: Text('همه')),
              DropdownMenuItem(value: 'contacts', child: Text('فقط مخاطبین')),
              DropdownMenuItem(value: 'nobody', child: Text('هیچ‌کس')),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => _lastSeen = v);
                _save();
              }
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _photo,
            decoration: const InputDecoration(labelText: 'نمایش عکس پروفایل'),
            items: const [
              DropdownMenuItem(value: 'everyone', child: Text('همه')),
              DropdownMenuItem(value: 'contacts', child: Text('فقط مخاطبین')),
              DropdownMenuItem(value: 'nobody', child: Text('هیچ‌کس')),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => _photo = v);
                _save();
              }
            },
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('تیک خوانده‌شدن پیام‌ها (Read Receipts)'),
            value: _readReceipts,
            onChanged: (v) {
              setState(() => _readReceipts = v);
              _save();
            },
          ),
          const Divider(height: 32),
          Text(l10n.tr('blocked_users'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          StreamBuilder<List<String>>(
            stream: blockedStream,
            builder: (_, snap) {
              final ids = snap.data ?? [];
              if (ids.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('کاربر مسدودی وجود ندارد.'),
                );
              }
              return Column(
                children: ids
                    .map(
                      (id) => ListTile(
                        title: Text(id),
                        trailing: TextButton(
                          onPressed: () => ref.read(firestoreServiceProvider).unblockUser(id),
                          child: Text(l10n.tr('unblock_user')),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../providers/app_providers.dart';
import '../auth/phone_auth_screen.dart';
import '../auth/profile_setup_screen.dart';
import 'devices_screen.dart';
import 'privacy_settings_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('settings'))),
      body: ListView(
        children: [
          if (profile != null)
            ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: KeyhanColors.cosmicBlue,
                backgroundImage: profile.photoUrl.isNotEmpty
                    ? CachedNetworkImageProvider(profile.photoUrl)
                    : null,
                child: profile.photoUrl.isEmpty
                    ? Text(
                        profile.displayName.isNotEmpty ? profile.displayName[0] : 'K',
                        style: const TextStyle(color: Colors.white, fontSize: 22),
                      )
                    : null,
              ),
              title: Text(profile.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('@${profile.username}\n${profile.bio}'),
              trailing: IconButton(
                icon: const Icon(Icons.edit_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
                  );
                },
              ),
            ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_rounded),
            title: Text(l10n.tr('dark_mode')),
            value: themeMode == ThemeMode.dark,
            onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
          ),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(l10n.tr('language')),
            subtitle: Text(locale.languageCode == 'fa' ? 'فارسی (RTL)' : 'English (LTR)'),
            onTap: () {
              final next = locale.languageCode == 'fa' ? const Locale('en') : const Locale('fa');
              ref.read(localeProvider.notifier).setLocale(next);
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline_rounded),
            title: Text(l10n.tr('privacy_settings')),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrivacySettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.devices_rounded),
            title: Text(l10n.tr('devices')),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DevicesScreen()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.tr('logout')),
            onTap: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const PhoneAuthScreen()),
                  (_) => false,
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_rounded, color: KeyhanColors.dangerRed),
            title: Text(
              l10n.tr('delete_account'),
              style: const TextStyle(color: KeyhanColors.dangerRed),
            ),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.tr('delete_account')),
                  content: const Text('آیا از حذف کامل حساب کاربری و اطلاعات خود مطمئن هستید؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.tr('cancel')),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(
                        l10n.tr('confirm'),
                        style: const TextStyle(color: KeyhanColors.dangerRed),
                      ),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(authServiceProvider).deleteAccount();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const PhoneAuthScreen()),
                    (_) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

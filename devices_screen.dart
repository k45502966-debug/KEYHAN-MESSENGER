import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/device_model.dart';
import '../../providers/app_providers.dart';

class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('devices'))),
      body: StreamBuilder<List<DeviceModel>>(
        stream: fs.watchDevices(),
        builder: (_, snap) {
          final devices = snap.data ?? [];
          return ListView.separated(
            itemCount: devices.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = devices[i];
              return ListTile(
                leading: Icon(
                  d.platform == 'ios'
                      ? Icons.phone_iphone_rounded
                      : Icons.phone_android_rounded,
                ),
                title: Text(d.deviceName),
                subtitle: Text(
                  '${d.platform.toUpperCase()} · ${DateFormatter.formatLastSeen(d.lastActiveAt, isFa: l10n.isFa)}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: KeyhanColors.dangerRed),
                  onPressed: () => fs.revokeDevice(d.deviceId),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

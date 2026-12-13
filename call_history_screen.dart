import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/call_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import 'call_screen.dart';

class CallHistoryScreen extends ConsumerWidget {
  const CallHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rtc = ref.watch(webRtcServiceProvider);
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('calls'))),
      body: StreamBuilder<List<CallModel>>(
        stream: rtc.watchCallHistory(),
        builder: (_, snap) {
          final calls = snap.data ?? [];
          if (calls.isEmpty) {
            return Center(child: Text(l10n.tr('no_calls')));
          }
          return ListView.separated(
            itemCount: calls.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final call = calls[i];
              return FutureBuilder<UserModel?>(
                future: fs.getUser(call.calleeId),
                builder: (_, uSnap) {
                  final peer = uSnap.data;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: KeyhanColors.cosmicBlue,
                      child: Icon(
                        call.isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(peer?.displayName ?? call.calleeId),
                    subtitle: Text(
                      '${call.status} · ${DateFormatter.formatDuration(call.durationSec)} · ${DateFormatter.formatMessageTime(call.createdAt)}',
                    ),
                    trailing: IconButton(
                      icon: Icon(call.isVideo ? Icons.videocam_outlined : Icons.call_outlined),
                      onPressed: peer == null
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CallScreen(
                                    chatId: call.chatId,
                                    peerUid: peer.uid,
                                    peerName: peer.displayName,
                                    isVideo: call.isVideo,
                                  ),
                                ),
                              );
                            },
                    ),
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

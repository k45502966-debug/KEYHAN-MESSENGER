import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../models/call_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import 'call_screen.dart';

class IncomingCallScreen extends ConsumerWidget {
  final CallModel call;

  const IncomingCallScreen({super.key, required this.call});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: KeyhanColors.deepCosmosGradient),
        child: FutureBuilder<UserModel?>(
          future: ref.read(firestoreServiceProvider).getUser(call.callerId),
          builder: (_, snap) {
            final caller = snap.data;
            final name = caller?.displayName ?? 'تماس ورودی کیهان';
            return SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        call.isVideo ? l10n.tr('video_call') : l10n.tr('voice_call'),
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 24),
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: KeyhanColors.cosmicBlue,
                        child: Text(
                          name.isNotEmpty ? name[0] : 'K',
                          style: const TextStyle(fontSize: 40, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        name,
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          FloatingActionButton.large(
                            heroTag: 'reject',
                            backgroundColor: KeyhanColors.dangerRed,
                            onPressed: () async {
                              await ref.read(webRtcServiceProvider).rejectCall(call.callId);
                              if (context.mounted) Navigator.of(context).pop();
                            },
                            child: const Icon(Icons.call_end_rounded, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.tr('reject'), style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                      Column(
                        children: [
                          FloatingActionButton.large(
                            heroTag: 'accept',
                            backgroundColor: KeyhanColors.onlineGreen,
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => CallScreen(
                                    chatId: call.chatId,
                                    peerUid: call.callerId,
                                    peerName: name,
                                    isVideo: call.isVideo,
                                    incomingCall: call,
                                  ),
                                ),
                              );
                            },
                            child: Icon(
                              call.isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.tr('accept'), style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

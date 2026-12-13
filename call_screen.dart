import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/keyhan_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/call_model.dart';
import '../../providers/app_providers.dart';

class CallScreen extends ConsumerStatefulWidget {
  final String chatId;
  final String peerUid;
  final String peerName;
  final String peerPhoto;
  final bool isVideo;
  final CallModel? incomingCall;

  const CallScreen({
    super.key,
    required this.chatId,
    required this.peerUid,
    required this.peerName,
    this.peerPhoto = '',
    required this.isVideo,
    this.incomingCall,
  });

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  String? _callId;
  String _status = 'ringing';
  int _elapsedSec = 0;
  Timer? _durationTimer;

  @override
  void initState() {
    super.initState();
    _initCall();
  }

  Future<void> _initCall() async {
    await [
      Permission.microphone,
      if (widget.isVideo) Permission.camera,
    ].request();

    final rtc = ref.read(webRtcServiceProvider);

    void onState(String next) {
      if (!mounted) return;
      setState(() => _status = next);
      if (next == 'accepted' && _durationTimer == null) {
        _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _elapsedSec++);
        });
      }
      if (['ended', 'rejected', 'missed'].contains(next)) {
        _durationTimer?.cancel();
        rtc.disposeCall();
        if (mounted) Navigator.of(context).pop();
      }
    }

    if (widget.incomingCall != null) {
      _callId = widget.incomingCall!.callId;
      await rtc.answerCall(call: widget.incomingCall!, onStateChange: onState);
      onState('accepted');
    } else {
      _callId = await rtc.startCall(
        calleeId: widget.peerUid,
        chatId: widget.chatId,
        isVideo: widget.isVideo,
        onStateChange: onState,
      );
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    super.dispose();
  }

  Future<void> _hangUp() async {
    final rtc = ref.read(webRtcServiceProvider);
    if (_callId != null) {
      await rtc.endCall(_callId!, durationSec: _elapsedSec);
    } else {
      await rtc.disposeCall();
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rtc = ref.watch(webRtcServiceProvider);

    return Scaffold(
      backgroundColor: KeyhanColors.deepNavy,
      body: Stack(
        children: [
          if (widget.isVideo)
            Positioned.fill(
              child: RTCVideoView(
                rtc.remoteRenderer,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(gradient: KeyhanColors.deepCosmosGradient),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 56,
                      backgroundColor: KeyhanColors.cosmicBlue,
                      child: Text(
                        widget.peerName.isNotEmpty ? widget.peerName[0] : 'K',
                        style: const TextStyle(fontSize: 40, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      widget.peerName,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _status == 'accepted'
                          ? DateFormatter.formatDuration(_elapsedSec)
                          : l10n.tr('calling'),
                      style: const TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          if (widget.isVideo)
            Positioned(
              top: 52,
              right: 16,
              width: 112,
              height: 158,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: RTCVideoView(rtc.localRenderer, mirror: true),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _CallControlBtn(
                  icon: rtc.isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                  active: rtc.isMuted,
                  onTap: () => setState(() => rtc.toggleMute()),
                ),
                if (widget.isVideo) ...[
                  _CallControlBtn(
                    icon: rtc.isCameraOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
                    active: rtc.isCameraOff,
                    onTap: () => setState(() => rtc.toggleCamera()),
                  ),
                  _CallControlBtn(
                    icon: Icons.cameraswitch_rounded,
                    onTap: () => rtc.switchCamera(),
                  ),
                ],
                _CallControlBtn(
                  icon: rtc.isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                  active: rtc.isSpeakerOn,
                  onTap: () async {
                    await rtc.toggleSpeaker();
                    if (mounted) setState(() {});
                  },
                ),
                _CallControlBtn(
                  icon: Icons.call_end_rounded,
                  bgColor: KeyhanColors.dangerRed,
                  onTap: _hangUp,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final Color? bgColor;

  const _CallControlBtn({
    required this.icon,
    required this.onTap,
    this.active = false,
    this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 28,
        backgroundColor: bgColor ?? (active ? Colors.white : Colors.white24),
        child: Icon(
          icon,
          color: active && bgColor == null ? KeyhanColors.deepNavy : Colors.white,
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../core/theme/keyhan_colors.dart';
import '../core/utils/date_formatter.dart';

class VoiceRecorderButton extends StatefulWidget {
  final Future<void> Function(File audioFile, int durationSec) onVoiceRecorded;

  const VoiceRecorderButton({super.key, required this.onVoiceRecorded});

  @override
  State<VoiceRecorderButton> createState() => _VoiceRecorderButtonState();
}

class _VoiceRecorderButtonState extends State<VoiceRecorderButton> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_recording) {
      _timer?.cancel();
      final path = await _recorder.stop();
      final duration = _seconds;
      setState(() {
        _recording = false;
        _seconds = 0;
      });
      if (path != null && duration >= 1) {
        await widget.onVoiceRecorded(File(path), duration);
      }
    } else {
      if (!await _recorder.hasPermission()) return;
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/keyhan_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 96000),
        path: path,
      );
      setState(() {
        _recording = true;
        _seconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_recording) {
      return GestureDetector(
        onTap: _toggleRecording,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: KeyhanColors.dangerRed,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stop_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                DateFormatter.formatDuration(_seconds),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return IconButton(
      onPressed: _toggleRecording,
      icon: const Icon(Icons.mic_rounded),
      tooltip: 'ضبط پیام صوتی',
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../services/notification_service.dart';
import '../home/home_screen.dart';
import 'profile_setup_screen.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String verificationId;
  final int? resendToken;

  const OtpVerifyScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    this.resendToken,
  });

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final TextEditingController _otpController = TextEditingController();
  late String _verificationId;
  int _countdown = 60;
  Timer? _timer;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _countdown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 1) {
        t.cancel();
      }
      if (mounted) setState(() => _countdown = (_countdown - 1).clamp(0, 60));
    });
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if (code.length < 6) {
      setState(() => _error = 'کد ۶ رقمی را کامل وارد کنید.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      final cred = await authService.signInWithOtp(
        verificationId: _verificationId,
        smsCode: code,
      );

      final uid = cred.user?.uid;
      if (uid == null) throw Exception('Authentication failed');

      await NotificationService().initialize();
      final hasProfile = await authService.hasCompletedProfile(uid);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => hasProfile ? const HomeScreen() : const ProfileSetupScreen(),
        ),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'کد تأیید نادرست یا منقضی شده است.';
      });
    }
  }

  Future<void> _resend() async {
    final authService = ref.read(authServiceProvider);
    await authService.verifyPhoneNumber(
      phoneNumber: widget.phoneNumber,
      forceResendingToken: widget.resendToken,
      onCodeSent: (newId, _) {
        if (!mounted) return;
        setState(() => _verificationId = newId);
        _startTimer();
      },
      onAutoVerified: (_) {},
      onError: (e) {
        if (mounted) setState(() => _error = e.message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tr('verify_otp_title'))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.tr('verify_otp_desc')}\n${widget.phoneNumber}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, letterSpacing: 10, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(hintText: '••••••', counterText: ''),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _verify,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(l10n.tr('verify')),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _countdown == 0 ? _resend : null,
              child: Text(
                _countdown == 0
                    ? l10n.tr('resend_code')
                    : '${l10n.tr('resend_code')} ($_countdown)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

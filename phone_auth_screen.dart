import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/validators.dart';
import '../../providers/app_providers.dart';
import '../../widgets/keyhan_logo.dart';
import 'otp_verify_screen.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  Map<String, String> _selectedCountry = AppConstants.countryCodes.first;
  final TextEditingController _phoneController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final raw = _phoneController.text.trim();
    if (!Validators.isValidLocalPhone(raw)) {
      setState(() => _error = 'شماره تلفن واردشده معتبر نیست.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final fullPhone = Validators.normalizePhone(_selectedCountry['code']!, raw);
    final authService = ref.read(authServiceProvider);

    await authService.verifyPhoneNumber(
      phoneNumber: fullPhone,
      onCodeSent: (verificationId, resendToken) {
        if (!mounted) return;
        setState(() => _loading = false);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerifyScreen(
              phoneNumber: fullPhone,
              verificationId: verificationId,
              resendToken: resendToken,
            ),
          ),
        );
      },
      onAutoVerified: (credential) async {
        await authService.signInWithCredential(credential);
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = e.message ?? 'خطا در ارسال کد تأیید.';
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.language_rounded),
            onPressed: () {
              final current = ref.read(localeProvider);
              ref.read(localeProvider.notifier).setLocale(
                    Locale(current.languageCode == 'fa' ? 'en' : 'fa'),
                  );
            },
          ),
          IconButton(
            icon: const Icon(Icons.brightness_6_rounded),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Center(child: KeyhanLogo(size: 76)),
              const SizedBox(height: 24),
              Text(
                l10n.tr('phone_login_title'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.tr('phone_login_desc'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              DropdownButtonFormField<Map<String, String>>(
                value: _selectedCountry,
                decoration: InputDecoration(labelText: l10n.tr('select_country')),
                items: AppConstants.countryCodes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c['flag']}  ${l10n.isFa ? c['nameFa'] : c['nameEn']} (${c['code']})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCountry = val);
                },
              ),
              const SizedBox(height: 16),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.tr('phone_number'),
                    prefixText: '${_selectedCountry['code']}  ',
                    hintText: '9123456789',
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _loading ? null : _sendOtp,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(l10n.tr('send_otp')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_localizations.dart';
import '../core/theme/keyhan_colors.dart';
import '../providers/app_providers.dart';
import '../services/notification_service.dart';
import '../widgets/keyhan_logo.dart';
import 'auth/phone_auth_screen.dart';
import 'auth/profile_setup_screen.dart';
import 'home/home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _routeUser();
  }

  Future<void> _routeUser() async {
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final authService = ref.read(authServiceProvider);
    final user = authService.currentUser;

    if (user == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const PhoneAuthScreen()),
      );
      return;
    }

    await NotificationService().initialize();
    final hasProfile = await authService.hasCompletedProfile(user.uid);
    if (!mounted) return;

    if (!hasProfile) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      );
    } else {
      await authService.setPresence(true);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: KeyhanColors.deepCosmosGradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const KeyhanLogo(size: 96),
            const SizedBox(height: 24),
            Text(
              l10n.tr('app_name'),
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr('app_subtitle'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 36),
            const CircularProgressIndicator(color: KeyhanColors.electricBlue),
          ],
        ),
      ),
    );
  }
}

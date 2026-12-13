import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/keyhan_theme.dart';
import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';

class KeyhanApp extends ConsumerWidget {
  const KeyhanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final isFa = locale.languageCode == 'fa';

    return MaterialApp(
      title: 'KEYHAN Messenger',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: KeyhanTheme.light(isPersian: isFa),
      darkTheme: KeyhanTheme.dark(isPersian: isFa),
      locale: locale,
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}

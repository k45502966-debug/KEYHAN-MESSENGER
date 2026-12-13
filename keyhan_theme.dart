import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'keyhan_colors.dart';

class KeyhanTheme {
  KeyhanTheme._();

  static TextTheme _buildTextTheme(TextTheme base, bool isDark, bool isPersian) {
    final themed = isPersian
        ? GoogleFonts.vazirmatnTextTheme(base)
        : GoogleFonts.plusJakartaSansTextTheme(base);
    final primaryColor = isDark ? KeyhanColors.crispWhite : KeyhanColors.deepNavy;
    final secondaryColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

    return themed.copyWith(
      headlineLarge: themed.headlineLarge?.copyWith(
        color: primaryColor,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: themed.headlineMedium?.copyWith(
        color: primaryColor,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        color: primaryColor,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        color: primaryColor,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(color: primaryColor, height: 1.5),
      bodyMedium: themed.bodyMedium?.copyWith(color: secondaryColor, height: 1.5),
      bodySmall: themed.bodySmall?.copyWith(color: secondaryColor),
    );
  }

  static ThemeData dark({bool isPersian = true}) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: KeyhanColors.deepNavy,
      primaryColor: KeyhanColors.cosmicBlue,
      colorScheme: const ColorScheme.dark(
        primary: KeyhanColors.electricBlue,
        secondary: KeyhanColors.royalViolet,
        surface: KeyhanColors.midnightSlate,
        onPrimary: KeyhanColors.crispWhite,
        onSecondary: KeyhanColors.crispWhite,
        onSurface: KeyhanColors.crispWhite,
        error: KeyhanColors.dangerRed,
      ),
      textTheme: _buildTextTheme(base.textTheme, true, isPersian),
      appBarTheme: const AppBarTheme(
        backgroundColor: KeyhanColors.deepNavy,
        foregroundColor: KeyhanColors.crispWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KeyhanColors.midnightSlate,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: KeyhanColors.slateBorderDark, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KeyhanColors.midnightSlate,
        hintStyle: const TextStyle(color: Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.slateBorderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.slateBorderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.electricBlue, width: 1.6),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: KeyhanColors.midnightSlate,
        selectedItemColor: KeyhanColors.electricBlue,
        unselectedItemColor: Color(0xFF64748B),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: KeyhanColors.slateBorderDark,
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KeyhanColors.cosmicBlue,
          foregroundColor: KeyhanColors.crispWhite,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
    );
  }

  static ThemeData light({bool isPersian = true}) {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: KeyhanColors.softIce,
      primaryColor: KeyhanColors.cosmicBlue,
      colorScheme: const ColorScheme.light(
        primary: KeyhanColors.cosmicBlue,
        secondary: KeyhanColors.nebulaPurple,
        surface: KeyhanColors.crispWhite,
        onPrimary: KeyhanColors.crispWhite,
        onSecondary: KeyhanColors.crispWhite,
        onSurface: KeyhanColors.deepNavy,
        error: KeyhanColors.dangerRed,
      ),
      textTheme: _buildTextTheme(base.textTheme, false, isPersian),
      appBarTheme: const AppBarTheme(
        backgroundColor: KeyhanColors.crispWhite,
        foregroundColor: KeyhanColors.deepNavy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: KeyhanColors.crispWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: KeyhanColors.slateBorderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: KeyhanColors.crispWhite,
        hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.slateBorderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.slateBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: KeyhanColors.cosmicBlue, width: 1.6),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: KeyhanColors.crispWhite,
        selectedItemColor: KeyhanColors.cosmicBlue,
        unselectedItemColor: Color(0xFF64748B),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: KeyhanColors.slateBorderLight,
        thickness: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KeyhanColors.cosmicBlue,
          foregroundColor: KeyhanColors.crispWhite,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
    );
  }
}

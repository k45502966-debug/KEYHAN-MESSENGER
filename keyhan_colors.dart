import 'package:flutter/material.dart';

class KeyhanColors {
  KeyhanColors._();

  // Brand Core Palette: Deep Navy, Cosmic Blue, Nebula Purple, Crisp White
  static const Color deepNavy = Color(0xFF0A1128);
  static const Color midnightSlate = Color(0xFF101935);
  static const Color cosmicSurface = Color(0xFF162244);
  static const Color cosmicBlue = Color(0xFF2563EB);
  static const Color electricBlue = Color(0xFF3B82F6);
  static const Color nebulaPurple = Color(0xFF6D28D9);
  static const Color royalViolet = Color(0xFF8B5CF6);
  static const Color crispWhite = Color(0xFFFFFFFF);
  static const Color softIce = Color(0xFFF4F7FC);
  static const Color slateBorderLight = Color(0xFFE2E8F0);
  static const Color slateBorderDark = Color(0xFF243258);

  // Semantic Colors
  static const Color onlineGreen = Color(0xFF10B981);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color readReceiptBlue = Color(0xFF38BDF8);

  // Signature Gradient (Navy -> Blue -> Purple)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cosmicBlue, nebulaPurple],
  );

  static const LinearGradient deepCosmosGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [deepNavy, Color(0xFF131B3A), Color(0xFF1C1642)],
  );
}

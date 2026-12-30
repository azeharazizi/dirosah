import 'package:flutter/material.dart';

class DirosahColors {
  static const String fontSans = 'PlusJakartaSans';
  static const String fontArabic = 'Amiri';

  // Primary Palette (Sajda / Luxury Emerald & Warm Ivory)
  static const Color primaryGreen = Color(0xFF075B46);
  static const Color deepGreen = Color(0xFF0C3B2E);
  static const Color darkForest = Color(0xFF06231C);
  static const Color lightGreen = Color(0xFFE7F3EF);
  static const Color softMint = Color(0xFFD2E9E1);
  static const Color emeraldGreen = Color(0xFF0F766E);

  // Gold & Warm Sand Accents
  static const Color goldAccent = Color(0xFFD6B66C);
  static const Color goldLight = Color(0xFFF6EFE0);
  static const Color goldDark = Color(0xFF96742E);
  static const Color goldShimmer = Color(0xFFEAD196);

  // Background & Surface
  static const Color ivoryBg = Color(0xFFF7F5EF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardSecondary = Color(0xFFFAF8F3);
  static const Color surfaceWarm = Color(0xFFF1EEE5);
  static const Color border = Color(0xFFE5E7E1);
  static const Color borderLight = Color(0xFFECEEE9);

  // Text Hierarchy
  static const Color textPrimary = Color(0xFF17231E);
  static const Color textSecondary = Color(0xFF5C6B64);
  static const Color textMuted = Color(0xFF94A19B);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textGold = Color(0xFFA88234);

  // Status & Semantic
  static const Color success = Color(0xFF0D9468);
  static const Color successBg = Color(0xFFE4F6EF);
  static const Color warning = Color(0xFFD97706);
  static const Color alert = Color(0xFFDC2626);

  // Gradients
  static const LinearGradient greenHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B644E), Color(0xFF0A4335), Color(0xFF06261E)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient twilightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0E4D3D), Color(0xFF082E25), Color(0xFF051C16)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE9CF8E), Color(0xFFD6B66C), Color(0xFFB58E3E)],
  );

  static const LinearGradient cardSoftGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFFCFBF8)],
  );

  /// Formats number into Indonesian Rupiah (e.g. Rp 24.500.000)
  static String formatRupiah(double amount, {bool compact = false}) {
    if (compact) {
      if (amount >= 1000000) {
        final juta = amount / 1000000;
        final str = juta % 1 == 0
            ? juta.toInt().toString()
            : juta.toStringAsFixed(1).replaceAll('.', ',');
        return 'Rp $str Jt';
      } else if (amount >= 1000) {
        return 'Rp ${(amount / 1000).toInt()} Rb';
      }
    }
    final intVal = amount.round();
    final chars = intVal.toString().split('');
    final buffer = StringBuffer();
    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && (chars.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(chars[i]);
    }
    return 'Rp ${buffer.toString()}';
  }
}

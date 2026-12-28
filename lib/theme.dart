import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReWearColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceLow = Color(0xFFF7F6FC);
  static const Color surfaceContainer = Color(0xFFF2F1F8);
  static const Color surfaceHigh = Color(0xFFEBE9F4);
  static const Color surfaceHighest = Color(0xFFE2DFEF);
  static const Color inverseSurface = Color(0xFF1E1B33);
  static const Color inverseOnSurface = Color(0xFFF7F6FC);

  static const Color onSurface = Color(0xFF141224);
  static const Color onSurfaceVariant = Color(0xFF66647A);
  static const Color outline = Color(0xFF8F8DA3);
  static const Color outlineVariant = Color(0xFFE0DEEB);

  static const Color primary = Color(0xFF4A0D9C);
  static const Color primaryContainer = Color(0xFF5D12B8);
  static const Color primaryFixed = Color(0xFFEFE8FF);
  static const Color onPrimaryFixed = Color(0xFF2B0663);

  static const Color secondary = Color(0xFFC81D60);
  static const Color secondaryContainer = Color(0xFFFCE7F0);
  static const Color onSecondaryContainer = Color(0xFF9B1048);

  static const Color tertiary = Color(0xFF0B4A68);
  static const Color tertiaryFixed = Color(0xFFE0F2FE);

  static const Color error = Color(0xFFC81D4E);
  static const Color errorContainer = Color(0xFFFFE4EC);

  static const Color mintSoft = Color(0xFFF3ECFF);
  static const Color success = Color(0xFF15803D);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color amber = Color(0xFFD97706);
  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color imageFallback = Color(0xFFD7D6DE);
  static const Color imageFallbackText = Color(0xFF6F6D82);
}

class ReWearGradients {
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC81D60),
      Color(0xFF6C12A8),
      Color(0xFF4A0D9C),
    ],
  );

  static const LinearGradient boost = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFB81258),
      Color(0xFF6A10A8),
      Color(0xFF3C1882),
      Color(0xFF0A4663),
    ],
  );

  static const LinearGradient hubPastel = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFCE7F3),
      Color(0xFFF3E8FF),
      Color(0xFFE8EEFF),
    ],
  );

  static const LinearGradient payouts = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6A10A8),
      Color(0xFF4A0D9C),
      Color(0xFF340773),
    ],
  );

  static const LinearGradient revenueBar = LinearGradient(
    colors: [
      Color(0xFFC81D60),
      Color(0xFF6D10A8),
      Color(0xFF2563EB),
    ],
  );
}

ThemeData buildReWearTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: ReWearColors.surface,
    colorScheme: const ColorScheme.light(
      primary: ReWearColors.primary,
      onPrimary: Colors.white,
      primaryContainer: ReWearColors.primaryFixed,
      onPrimaryContainer: ReWearColors.onPrimaryFixed,
      secondary: ReWearColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: ReWearColors.secondaryContainer,
      onSecondaryContainer: ReWearColors.onSecondaryContainer,
      surface: ReWearColors.surface,
      onSurface: ReWearColors.onSurface,
      error: ReWearColors.error,
      onError: Colors.white,
      outline: ReWearColors.outlineVariant,
    ),
  );

  final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
    bodyColor: ReWearColors.onSurface,
    displayColor: ReWearColors.onSurface,
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xF2FFFFFF),
      foregroundColor: ReWearColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    dividerColor: ReWearColors.outlineVariant,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ReWearColors.inverseSurface,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

String formatEuro(num value, {bool decimals = false}) {
  final abs = value.abs();
  final raw = decimals ? abs.toStringAsFixed(2) : abs.toStringAsFixed(0);
  final parts = raw.split('.');
  final intPart = parts[0];
  final buffer = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    final posFromEnd = intPart.length - i;
    buffer.write(intPart[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write(',');
    }
  }
  final formatted = decimals && parts.length > 1
      ? '${buffer.toString()}.${parts[1]}'
      : buffer.toString();
  return value < 0 ? '-€$formatted' : '€$formatted';
}

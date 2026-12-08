import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Satu sumber warna untuk seluruh aplikasi, supaya konsisten.
class AiroColors {
  static const ink = Color(0xFF17352B);
  static const muted = Color(0xFF5A7A6A);
  static const bg = Color(0xFFF1F9F3);
  static const surface = Colors.white;
  static const line = Color(0xFFD8EBDD);
  static const mint = Color(0xFFDDF3E4);
  static const primary = Color(0xFF1E9E5A); // daun
  static const primaryDark = Color(0xFF137A43);
  static const sun = Color(0xFFFFC857); // aksen hangat maskot
  static const sky = Color(0xFFCDEBF2);

  // Status ruangan
  static const aman = Color(0xFF1E9E5A);
  static const sirkulasi = Color(0xFFE9A914);
  static const waspada = Color(0xFFEE7B30);
  static const tidakSehat = Color(0xFFE5484D);

  static Color forStatus(String status) {
    switch (status) {
      case 'Aman':
        return aman;
      case 'Perlu Sirkulasi':
        return sirkulasi;
      case 'Waspada':
        return waspada;
      default:
        return tidakSehat;
    }
  }

  /// Versi lebih gelap untuk teks di atas latar terang (kontras lebih baik).
  static Color inkForStatus(String status) {
    switch (status) {
      case 'Aman':
        return const Color(0xFF137A43);
      case 'Perlu Sirkulasi':
        return const Color(0xFF8A5F00);
      case 'Waspada':
        return const Color(0xFFA9470A);
      default:
        return const Color(0xFFB42328);
    }
  }

  /// Warna level ISPU 0..4 (baik .. berbahaya).
  static Color forIspu(int level) {
    switch (level) {
      case 0:
        return aman;
      case 1:
        return sirkulasi;
      case 2:
        return waspada;
      case 3:
        return tidakSehat;
      default:
        return const Color(0xFF8E2A4B);
    }
  }
}

ThemeData buildAiroTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AiroColors.primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: AiroColors.primary,
        surface: AiroColors.surface,
        onSurface: AiroColors.ink,
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = GoogleFonts.nunitoTextTheme(base.textTheme)
      .apply(bodyColor: AiroColors.ink, displayColor: AiroColors.ink);
  return base.copyWith(
    scaffoldBackgroundColor: AiroColors.bg,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AiroColors.bg,
      foregroundColor: AiroColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AiroColors.primary.withValues(alpha: 0.16),
      labelTextStyle: WidgetStatePropertyAll(
        text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AiroColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
    ),
  );
}

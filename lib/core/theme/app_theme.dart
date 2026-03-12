import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Dark Palette
  static const darkBg = Color(0xFF080C14);
  static const darkSurface = Color(0xFF111827);
  static const darkCard = Color(0xFF1A2235);
  static const darkCardBorder = Color(0xFF1E3A5F);
  static const darkVariant = Color(0xFF232D42);

  // Light Palette
  static const lightBg = Color(0xFFF0F4FF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF8FAFF);
  static const lightCardBorder = Color(0xFFDDE3F0);
  static const lightVariant = Color(0xFFEEF2FF);

  // Accent (shared)
  static const accent = Color(0xFF00D4FF);
  static const accentDeep = Color(0xFF0096B3);
  static const accentPurple = Color(0xFF7C3AED);
  static const accentGold = Color(0xFFFFB547);
  static const success = Color(0xFF10B981);
  static const error = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);

  // Dark text
  static const darkTextPrimary = Color(0xFFF8FAFC);
  static const darkTextSecondary = Color(0xFF94A3B8);
  static const darkTextMuted = Color(0xFF475569);

  // Light text
  static const lightTextPrimary = Color(0xFF0F172A);
  static const lightTextSecondary = Color(0xFF475569);
  static const lightTextMuted = Color(0xFF94A3B8);
}

class AppTheme {
  AppTheme._();

  static TextTheme _buildTextTheme(Color primary, Color secondary, Color muted) {
    return GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.2),
      displayMedium: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.8),
      headlineLarge: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 18, fontWeight: FontWeight.w700),
      titleLarge: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 16, fontWeight: FontWeight.w700),
      titleMedium: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 15, fontWeight: FontWeight.w600),
      titleSmall: GoogleFonts.plusJakartaSans(
        color: secondary, fontSize: 13, fontWeight: FontWeight.w600),
      bodyLarge: GoogleFonts.plusJakartaSans(
        color: secondary, fontSize: 15, fontWeight: FontWeight.w400, height: 1.6),
      bodyMedium: GoogleFonts.plusJakartaSans(
        color: secondary, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: GoogleFonts.plusJakartaSans(
        color: muted, fontSize: 12, fontWeight: FontWeight.w400),
      labelLarge: GoogleFonts.plusJakartaSans(
        color: primary, fontSize: 14, fontWeight: FontWeight.w700),
      labelSmall: GoogleFonts.plusJakartaSans(
        color: muted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.0),
    );
  }

  static ThemeData dark() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.darkBg,
      systemNavigationBarIconBrightness: Brightness.light,
    ));

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.accentPurple,
        surface: AppColors.darkSurface,
        surfaceContainerHighest: AppColors.darkBg,
        onPrimary: AppColors.darkBg,
        onSurface: AppColors.darkTextPrimary,
        error: AppColors.error,
      ),
      textTheme: _buildTextTheme(
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
        AppColors.darkTextMuted,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.darkTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkCardBorder, width: 1),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.darkTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkCardBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.darkTextMuted, fontSize: 14),
        prefixIconColor: AppColors.darkTextMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.accent,
        inactiveTrackColor: AppColors.darkVariant,
        thumbColor: AppColors.accent,
        overlayColor: AppColors.accent.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkVariant,
        selectedColor: AppColors.accent.withValues(alpha: 0.2),
        side: const BorderSide(color: AppColors.darkCardBorder),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.darkTextSecondary, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkCardBorder,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.darkTextSecondary),
    );
  }

  static ThemeData light() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.lightBg,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentDeep,
        secondary: AppColors.accentPurple,
        surface: AppColors.lightSurface,
        surfaceContainerHighest: AppColors.lightBg,
        onPrimary: Colors.white,
        onSurface: AppColors.lightTextPrimary,
        error: AppColors.error,
      ),
      textTheme: _buildTextTheme(
        AppColors.lightTextPrimary,
        AppColors.lightTextSecondary,
        AppColors.lightTextMuted,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.lightBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppColors.lightTextPrimary),
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.lightTextPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightCardBorder, width: 1),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.accentDeep,
        unselectedItemColor: AppColors.lightTextMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightCardBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accentDeep, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.lightTextMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.accentDeep,
        inactiveTrackColor: AppColors.lightCardBorder,
        thumbColor: AppColors.accentDeep,
        overlayColor: AppColors.accentDeep.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightVariant,
        selectedColor: AppColors.accentDeep.withValues(alpha: 0.1),
        side: const BorderSide(color: AppColors.lightCardBorder),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: AppColors.lightTextSecondary, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightCardBorder,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.lightTextSecondary),
    );
  }
}

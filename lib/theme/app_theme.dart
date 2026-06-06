import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color forestGreen = Color(0xFF1B4332);
  static const Color leafGreen = Color(0xFF2D6A4F);
  static const Color mintGreen = Color(0xFF52B788);
  static const Color paleGreen = Color(0xFFD8F3DC);
  static const Color cream = Color(0xFFF5F0E8);
  static const Color ivory = Color(0xFFFAF7F2);
  static const Color amber = Color(0xFFD4A017);
  static const Color warmAmber = Color(0xFFE8B84B);
  static const Color terracotta = Color(0xFFC1440E);
  static const Color darkBrown = Color(0xFF2C1A0E);
  static const Color softBrown = Color(0xFF6B4226);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMedium = Color(0xFF4A4A4A);
  static const Color textLight = Color(0xFF8A8A8A);
  static const Color cardShadow = Color(0x1A1B4332);
  static const Color white = Color(0xFFFFFFFF);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.ivory,
    colorScheme: const ColorScheme.light(
      primary: AppColors.forestGreen,
      secondary: AppColors.amber,
      surface: AppColors.white,
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 34, fontWeight: FontWeight.w700, color: AppColors.forestGreen,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.forestGreen,
      ),
      titleLarge: GoogleFonts.playfairDisplay(
        fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.darkBrown,
      ),
      titleMedium: GoogleFonts.lato(
        fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textDark,
      ),
      bodyLarge: GoogleFonts.lato(
        fontSize: 15, color: AppColors.textMedium, height: 1.6,
      ),
      bodyMedium: GoogleFonts.lato(
        fontSize: 14, color: AppColors.textMedium, height: 1.5,
      ),
      labelLarge: GoogleFonts.lato(
        fontSize: 13, fontWeight: FontWeight.w600,
        letterSpacing: 0.8, color: AppColors.textLight,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.forestGreen,
      foregroundColor: AppColors.cream,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.playfairDisplay(
        fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.cream,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    ),
    // ✅ CardThemeData au lieu de CardTheme (Flutter 3.44+)
    cardTheme: const CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}
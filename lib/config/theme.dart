import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tada_tracking_system/config/typography.dart';

class AppTheme {
  // Colors - Exact match to React Tailwind colors
  static const Color primary = Color(0xFF2563EB);
  static const Color secondary = Color(0xFF10B981);
  static const Color danger = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  
  static const Color bgLight = Color(0xFFF1F5F9);
  static const Color bgDark = Color(0xFF0F172A);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  
  // Gradient colors
  static const Color gradientStart = Color(0xFF1E3A8A);
  static const Color gradientEnd = Color(0xFF1E293B);
  
  // Card colors
  static const Color cardBg = Colors.white;
  static const Color blueBg = Color(0xFFEFF6FF);
  static const Color emeraldBg = Color(0xFFF0FDF4);
  static const Color purpleBg = Color(0xFFFAF5FF);
  static const Color orangeBg = Color(0xFFFEF3C7);

  static const Color kaziRed = Color(0xFFD32F2F);
  static const Color kaziGold = Color(0xFFF9A825);
  static const Color kaziPurple = Color(0xFF7B1FA2);
  static const Color kaziPink = Color(0xFFFFB6C1);
  static const Color kaziBlack = Color(0xFF1E1E1E);
  
  static ThemeData lightTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primary,
      scaffoldBackgroundColor: bgLight,
      textTheme: _buildTextTheme(context),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  /// Build text theme using AppTypography system
  ///
  /// This integrates the centralized typography system with Flutter's theme
  static TextTheme _buildTextTheme(BuildContext context) {
    return TextTheme(
      displayLarge: AppTypography.displayLarge(context),
      displayMedium: AppTypography.displayMedium(context),
      displaySmall: AppTypography.displaySmall(context),
      headlineLarge: AppTypography.headlineLarge(context),
      headlineMedium: AppTypography.headlineMedium(context),
      headlineSmall: AppTypography.headlineSmall(context),
      titleLarge: AppTypography.titleLarge(context),
      titleMedium: AppTypography.titleMedium(context),
      titleSmall: AppTypography.titleSmall(context),
      bodyLarge: AppTypography.bodyLarge(context),
      bodyMedium: AppTypography.bodyMedium(context),
      bodySmall: AppTypography.bodySmall(context, color: textSecondary),
      labelLarge: AppTypography.labelLarge(context),
      labelMedium: AppTypography.labelMedium(context),
      labelSmall: AppTypography.labelSmall(context, color: textSecondary),
    );
  }
}

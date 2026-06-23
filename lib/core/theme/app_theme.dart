import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: AppColors.saugePrincipal,
      scaffoldBackgroundColor: AppColors.blancIvoire,
      colorScheme: const ColorScheme.light(
        primary: AppColors.saugePrincipal,
        secondary: AppColors.orDoux,
        background: AppColors.blancIvoire,
        surface: AppColors.cremeChaud,
        error: AppColors.danger,
        onPrimary: AppColors.blancIvoire,
        onSecondary: AppColors.encre,
        onBackground: AppColors.encre,
        onSurface: AppColors.encre,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.blancIvoire.withOpacity(0.9),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.encre),
        titleTextStyle: GoogleFonts.cormorantGaramond(
          color: AppColors.saugeProfond,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 56,
          fontWeight: FontWeight.w400,
          color: AppColors.encre,
          height: 1.1,
          letterSpacing: -0.015,
        ),
        displayMedium: GoogleFonts.cormorantGaramond(
          fontSize: 40,
          fontWeight: FontWeight.w400,
          color: AppColors.encre,
          height: 1.2,
        ),
        titleLarge: GoogleFonts.cormorantGaramond(
          fontSize: 28,
          fontWeight: FontWeight.w500,
          color: AppColors.encre,
          height: 1.3,
        ),
        bodyLarge: GoogleFonts.lora(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.encre,
          height: 1.7,
        ),
        bodyMedium: GoogleFonts.lora(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.pierreChaude,
          height: 1.65,
        ),
        labelLarge: GoogleFonts.raleway(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.encre,
          letterSpacing: 1.2,
        ),
        labelSmall: GoogleFonts.raleway(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.orDoux,
          letterSpacing: 2.0,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saugePrincipal,
          foregroundColor: AppColors.blancIvoire,
          textStyle: GoogleFonts.raleway(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.3,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.saugeProfond,
          side: const BorderSide(color: AppColors.saugePrincipal, width: 1.5),
          textStyle: GoogleFonts.raleway(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.3,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cremeChaud,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.craie, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.craie, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.saugePrincipal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        hintStyle: GoogleFonts.lora(
          fontSize: 16,
          fontStyle: FontStyle.italic,
          color: AppColors.pierreChaude.withOpacity(0.6),
        ),
        labelStyle: GoogleFonts.raleway(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.pierreChaude,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

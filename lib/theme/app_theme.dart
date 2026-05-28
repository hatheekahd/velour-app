import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary     = Color(0xFFE8333A);
  static const Color darkBrown   = Color(0xFF2C1A0E);
  static const Color white       = Color(0xFFFFFFFF);
  static const Color black       = Color(0xFF000000);
  static const Color lightGrey   = Color(0xFFF5F5F5);
  static const Color grey        = Color(0xFF9E9E9E);
  static const Color darkGrey    = Color(0xFF424242);
  static const Color priceColor  = Color(0xFFE8333A);
  static const Color starColor   = Color(0xFFFFB800);
  static const Color cardBg      = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE0E0E0);
  static const Color navBarBg    = Color(0xFFE8333A);
}

/// Balanced medium font-size scale
class F {
  static const double tiny   = 11; // badges, micro labels
  static const double xs     = 12; // captions, helper text
  static const double sm     = 13; // secondary body, hints
  static const double base   = 14; // primary body text
  static const double md     = 15; // slightly emphasized body
  static const double lg     = 16; // section labels, buttons
  static const double xl     = 18; // screen subtitles
  static const double xxl    = 20; // screen titles
  static const double h2     = 22; // major headings
  static const double h1     = 26; // top-level brand / hero
}

class AppTheme {
  static TextTheme _baseTextTheme(TextTheme base) => base.copyWith(
        displayLarge:   base.displayLarge  ?.copyWith(fontSize: 30, fontWeight: FontWeight.bold),
        displayMedium:  base.displayMedium ?.copyWith(fontSize: F.h1, fontWeight: FontWeight.bold),
        displaySmall:   base.displaySmall  ?.copyWith(fontSize: F.h2, fontWeight: FontWeight.bold),
        headlineLarge:  base.headlineLarge ?.copyWith(fontSize: F.h2, fontWeight: FontWeight.bold),
        headlineMedium: base.headlineMedium?.copyWith(fontSize: F.xxl, fontWeight: FontWeight.w600),
        headlineSmall:  base.headlineSmall ?.copyWith(fontSize: F.xl,  fontWeight: FontWeight.w600),
        titleLarge:     base.titleLarge    ?.copyWith(fontSize: F.lg,  fontWeight: FontWeight.w600),
        titleMedium:    base.titleMedium   ?.copyWith(fontSize: F.md,  fontWeight: FontWeight.w500),
        titleSmall:     base.titleSmall    ?.copyWith(fontSize: F.base,fontWeight: FontWeight.w500),
        bodyLarge:      base.bodyLarge     ?.copyWith(fontSize: F.md,  height: 1.6),
        bodyMedium:     base.bodyMedium    ?.copyWith(fontSize: F.base,height: 1.6),
        bodySmall:      base.bodySmall     ?.copyWith(fontSize: F.sm,  height: 1.5),
        labelLarge:     base.labelLarge    ?.copyWith(fontSize: F.lg,  fontWeight: FontWeight.w600),
        labelMedium:    base.labelMedium   ?.copyWith(fontSize: F.base,fontWeight: FontWeight.w500),
        labelSmall:     base.labelSmall    ?.copyWith(fontSize: F.xs),
      );

  static ThemeData get lightTheme {
    final base = GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme);
    final textTheme = _baseTextTheme(base);

    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.darkBrown,
        surface: AppColors.white,
        onSurface: AppColors.black,
      ),
      textTheme: textTheme,

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          textStyle: GoogleFonts.poppins(
              fontSize: F.lg, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          textStyle: GoogleFonts.poppins(
              fontSize: F.md, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        filled: true,
        fillColor: AppColors.white,
        hintStyle: GoogleFonts.poppins(
            fontSize: F.base, color: AppColors.grey),
        labelStyle: GoogleFonts.poppins(
            fontSize: F.sm, color: AppColors.grey),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme:
            const IconThemeData(color: AppColors.black, size: 24),
        titleTextStyle: GoogleFonts.poppins(
            fontSize: F.xl,
            fontWeight: FontWeight.bold,
            color: AppColors.black),
      ),

      snackBarTheme: SnackBarThemeData(
        contentTextStyle: GoogleFonts.poppins(
            fontSize: F.base, color: AppColors.white),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme);
    final textTheme = _baseTextTheme(base);

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.darkBrown,
        surface: Color(0xFF1E1E1E),
        onSurface: Colors.white,
      ),
      textTheme: textTheme,

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          textStyle: GoogleFonts.poppins(
              fontSize: F.lg, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white70),
          textStyle: GoogleFonts.poppins(
              fontSize: F.md, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF333333)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF333333)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        hintStyle: GoogleFonts.poppins(
            fontSize: F.base, color: Colors.white54),
        labelStyle: GoogleFonts.poppins(
            fontSize: F.sm, color: Colors.white54),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF121212),
        elevation: 0,
        iconTheme:
            const IconThemeData(color: Colors.white, size: 24),
        titleTextStyle: GoogleFonts.poppins(
            fontSize: F.xl,
            fontWeight: FontWeight.bold,
            color: Colors.white),
      ),

      snackBarTheme: SnackBarThemeData(
        contentTextStyle: GoogleFonts.poppins(
            fontSize: F.base, color: AppColors.white),
        backgroundColor: const Color(0xFF333333),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xFF1E1E1E),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

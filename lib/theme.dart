import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreadHubTheme {
  // Hex Colors mapped from design system tokens
  static const Color primaryColor = Color(0xFF8D4B00); // Wheat Gold
  static const Color primaryContainer = Color(0xFFB15F00); 
  static const Color secondaryColor = Color(0xFF944A23); // Toasted Brown
  static const Color secondaryContainer = Color(0xFFFD9E70);
  static const Color onSecondaryContainer = Color(0xFF76340E);
  static const Color tertiaryColor = Color(0xFF6E5E0D); // Butter Cream / Goldish
  static const Color tertiaryContainer = Color(0xFFBFAB56);
  static const Color backgroundColor = Color(0xFFFDF9E9);
  static const Color surfaceColor = Color(0xFFFDF9E9);
  
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8F4E4);
  static const Color surfaceContainer = Color(0xFFF2EEDE);
  static const Color surfaceContainerHigh = Color(0xFFECE8D9);
  static const Color surfaceContainerHighest = Color(0xFFE6E3D3);

  static const Color onSurface = Color(0xFF1C1C13);
  static const Color onSurfaceVariant = Color(0xFF554336);
  static const Color outlineColor = Color(0xFF887364);
  static const Color outlineVariant = Color(0xFFDBC2B0);
  
  static const Color errorColor = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryColor,
        onPrimary: Colors.white,
        primaryContainer: primaryContainer,
        onPrimaryContainer: Colors.white,
        secondary: secondaryColor,
        onSecondary: Colors.white,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: Color(0xFF76340E),
        tertiary: tertiaryColor,
        onTertiary: Colors.white,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: Color(0xFF4B3F00),
        error: errorColor,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surfaceColor,
        onSurface: onSurface,
        outline: outlineColor,
        outlineVariant: outlineVariant,
      ),
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        titleTextStyle: TextStyle(
          color: primaryColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: surfaceContainerHigh, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerLow,
        hintStyle: GoogleFonts.hankenGrotesk(
          color: onSurfaceVariant.withValues(alpha: 0.4),
          fontSize: 16,
        ),
        labelStyle: GoogleFonts.hankenGrotesk(
          color: onSurfaceVariant,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.literata(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.literata(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          color: onSurface,
          letterSpacing: -0.02,
        ),
        headlineLarge: GoogleFonts.literata(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        headlineMedium: GoogleFonts.literata(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: onSurface,
        ),
        bodyLarge: GoogleFonts.hankenGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: onSurface,
        ),
        bodyMedium: GoogleFonts.hankenGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: onSurface,
        ),
        labelLarge: GoogleFonts.hankenGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: onSurface,
          letterSpacing: 0.05,
        ),
        bodySmall: GoogleFonts.hankenGrotesk(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: onSurfaceVariant,
        ),
      ),
    );
  }

  // Shadow for artisan/bento cards: warm soft tinted shadow
  static List<BoxShadow> get artisanShadow {
    return [
      BoxShadow(
        color: const Color(0xFF78350F).withValues(alpha: 0.08),
        offset: const Offset(0, 4),
        blurRadius: 20,
        spreadRadius: 0,
      )
    ];
  }
}

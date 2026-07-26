import 'package:flutter/material.dart';

class AppTheme {
  // Primary Background
  static const Color background = Color(0xFFF9FAFB); // Light gray background
  // Secondary Surface
  static const Color surface = Color(0xFFFFFFFF); // White surface
  // Card Surface
  static const Color cardSurface = Color(0xFFFFFFFF); // White cards
  
  // Primary Neon Cyan -> Now Accent Green
  static const Color primaryNeonCyan = Color(0xFF0BA870);
  // Secondary Cyan -> Blue
  static const Color secondaryCyan = Color(0xFF3B82F6);
  // AI Glow Blue
  static const Color aiGlowBlue = Color(0xFF3B82F6);
  // Electric Purple
  static const Color electricPurple = Color(0xFF3B82F6);
  // Accent Green
  static const Color accentGreen = Color(0xFF0BA870); // Green from the image
  
  // Text Colors (Renamed conceptually, but keeping variable names for compatibility)
  static const Color softWhite = Color(0xFF111827); // Used for primary text (Dark Gray)
  static const Color mutedText = Color(0xFF6B7280); // Used for secondary text (Medium Gray)
  
  // Status Colors
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);

  // Transparent Glass
  static const Color transparentGlass = Color(0x08000000); // Very subtle dark overlay
  // Border Glow -> Now simple light border
  static const Color borderGlow = Color(0xFFE5E7EB);
  
  static const Color mutedTextDark = Color(0xFF9CA3AF); 
  static const Color accentGreenLight = Color(0xFFD1FAE5); 
  static const Color errorColorLight = Color(0xFFFEE2E2); 

  // Transport Colors
  static const Color transportBus = Color(0xFF3B82F6); // Blue
  static const Color transportMetro = Color(0xFF0BA870); // Green
  static const Color transportTrain = Color(0xFF3B82F6); // Blue
  static const Color transportCab = Color(0xFFF59E0B); // Orange
  static const Color transportWalking = Color(0xFF9CA3AF); // Gray
  static const Color transportFlight = Color(0xFF8B5CF6); // Purple

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.light, // Changed to light
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light( // Changed to light
      primary: accentGreen,
      secondary: accentGreen,
      surface: surface,
      background: background,
      error: errorColor,
    ),
    fontFamily: 'Inter',
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: softWhite, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(color: softWhite, fontWeight: FontWeight.bold),
      displaySmall: TextStyle(color: softWhite, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: softWhite, fontWeight: FontWeight.bold),
      headlineSmall: TextStyle(color: softWhite, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: softWhite, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: softWhite, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(color: mutedText, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(color: softWhite),
      bodyMedium: TextStyle(color: mutedText),
      bodySmall: TextStyle(color: mutedText),
    ),
    cardTheme: CardThemeData(
      color: cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: borderGlow, width: 1),
      ),
      elevation: 0,
      margin: const EdgeInsets.all(8),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentGreen, 
        foregroundColor: Colors.white,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: softWhite),
      titleTextStyle: TextStyle(
        color: softWhite,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surface,
      selectedItemColor: accentGreen,
      unselectedItemColor: mutedText,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGlow),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderGlow),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: accentGreen, width: 2),
      ),
      hintStyle: const TextStyle(color: mutedText),
      labelStyle: const TextStyle(color: softWhite),
    ),
  );

  static BoxDecoration glassDecoration = BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: borderGlow),
    boxShadow: const [
      BoxShadow(
        color: Color(0x0A000000), // Very light shadow
        blurRadius: 10,
        offset: Offset(0, 4),
      ),
    ],
  );

  static BoxDecoration primaryButtonDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    color: accentGreen,
  );
  
  static BoxDecoration secondaryButtonDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(12),
    color: background,
    border: Border.all(color: borderGlow),
  );
}

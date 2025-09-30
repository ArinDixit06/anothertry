import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import google_fonts

class AppTheme {
  static const double baseline = 16.0;
  static const double cornerRadius = 16.0; // Increased for modern appearance
  static const double gutter = 16.0;
  static const Color lowColor = Colors.green;
  static const Color mediumColor = Colors.orange;
  static const Color highColor = Colors.red;
  static const Color criticalColor = Colors.redAccent;
  static const Color primaryColor = Colors.yellow;

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: primaryColor,
      surface: Color(0xFF1A1A1A), // Slightly elevated surface from black
      onSurface: Colors.white,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      background: Colors.black,
      onBackground: Colors.white,
      error: Colors.redAccent,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.black,
    cardColor: const Color(0xFF1A1A1A), // Use the same elevated surface color for cards
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: GoogleFonts.roboto(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      ),
    ),
    textTheme: GoogleFonts.robotoTextTheme(
      const TextTheme(
        displayLarge: TextStyle(color: Colors.white, fontSize: 57, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(color: Colors.white, fontSize: 45, fontWeight: FontWeight.bold),
        displaySmall: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
        headlineLarge: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
        bodySmall: TextStyle(color: Colors.white54, fontSize: 12),
        labelLarge: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
        labelMedium: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w600),
        labelSmall: TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w500),
      ),
    ).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    cardTheme: CardThemeData( // Changed to CardThemeData
      elevation: 8, // Soft shadow for depth
      shadowColor: Colors.black.withOpacity(0.4), // Darker shadow for dark theme
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cornerRadius), // Rounded corners
      ),
      margin: const EdgeInsets.symmetric(horizontal: gutter, vertical: baseline / 2), // Consistent margins
      color: const Color(0xFF1A1A1A), // Elevated background
    ),
    inputDecorationTheme: InputDecorationTheme(
      labelStyle: GoogleFonts.roboto(color: Colors.white70),
      hintStyle: GoogleFonts.roboto(color: Colors.white54),
      filled: true,
      fillColor: const Color(0xFF1A1A1A), // Elevated background for input fields
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        borderSide: BorderSide.none, // No border by default
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        borderSide: const BorderSide(color: primaryColor, width: 2.0), // Highlight with primary color
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(cornerRadius),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: baseline, vertical: baseline),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryColor,
        textStyle: GoogleFonts.roboto(fontWeight: FontWeight.w600),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
        padding: const EdgeInsets.symmetric(horizontal: baseline * 1.5, vertical: baseline),
        textStyle: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16),
        elevation: 4, // Soft shadow for buttons
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: Colors.black,
      elevation: 8, // Soft shadow for FAB
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color(0xFF1A1A1A), // Elevated background for nav bar
      selectedItemColor: primaryColor,
      unselectedItemColor: Colors.white54, // Subtle unselected color
      elevation: 0, // Minimal look
      type: BottomNavigationBarType.fixed, // Ensure all labels are visible
      selectedLabelStyle: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 12),
      unselectedLabelStyle: GoogleFonts.roboto(fontWeight: FontWeight.normal, fontSize: 12),
    ),
    // Add a default page transition for smooth navigation
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}

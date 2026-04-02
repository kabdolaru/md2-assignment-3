import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Using Google Fonts substitutes for the requested fonts:
  // San Francisco Pro -> Inter (very similar for UI) or specify Inter directly for all
  // Since SF Pro is restricted to Apple, we'll use Inter for headers and Roboto/Inter for body.
  // Actually, Inter is the best modern replacement for SF Pro in Flutter.
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      primaryColor: Colors.black,
      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.black87,
        surface: Colors.white,
        error: Colors.red,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.black,
        onError: Colors.white,
      ),
      // Inter is widely considered the best cross-platform alternative to SF Pro.
      // We will use Inter for Headlines (Main elements)
      // and Roboto for Secondary (Body/Subtitles)
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.inter(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 20),
        bodyLarge: GoogleFonts.roboto(color: Colors.black),
        bodyMedium: GoogleFonts.roboto(color: Colors.black87),
        bodySmall: GoogleFonts.roboto(color: Colors.black87),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: GoogleFonts.inter(
          color: Colors.black, 
          fontSize: 24, 
          fontWeight: FontWeight.w700
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.black,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        labelStyle: GoogleFonts.roboto(color: Colors.black54),
        hintStyle: GoogleFonts.roboto(color: Colors.black38),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        extendedTextStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }
}

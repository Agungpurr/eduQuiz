import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF4CAF50);
  static const Color primaryDark = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFFFF9800);
  static const Color accent = Color(0xFF2196F3);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFF44336);
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);

  // Mapel colors
  static const Map<String, Color> mapelColors = {
    'Matematika': Color(0xFF3F51B5),
    'IPA': Color(0xFF4CAF50),
    'IPS': Color(0xFFFF9800),
    'B.Indonesia': Color(0xFFE91E63),
  };

  static const Map<String, IconData> mapelIcons = {
    'Matematika': Icons.calculate,
    'IPA': Icons.science,
    'IPS': Icons.public,
    'B.Indonesia': Icons.menu_book,
  };

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        surface: surface,
        background: background,
      ),
      textTheme: GoogleFonts.nunitoTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle:
              GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 1),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: surface,
      ),
    );
  }
}

class AppConstants {
  static const List<String> kelasList = ['4', '5', '6'];
  static const List<String> mapelList = [
    'Matematika',
    'IPA',
    'IPS',
    'B.Indonesia'
  ];
  static const List<String> tingkatList = ['mudah', 'sedang', 'sulit'];

  static const Map<String, String> tingkatLabel = {
    'mudah': 'Mudah',
    'sedang': 'Sedang',
    'sulit': 'Sulit',
  };

  static const Map<String, Color> tingkatColors = {
    'mudah': Color(0xFF4CAF50),
    'sedang': Color(0xFFFF9800),
    'sulit': Color(0xFFF44336),
  };

  static const Map<String, int> tingkatPoin = {
    'mudah': 10,
    'sedang': 15,
    'sulit': 20,
  };
}

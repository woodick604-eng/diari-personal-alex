// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // Paleta de colors
  static const Color _primaryLight = Color(0xFF2D6A4F);
  static const Color _secondaryLight = Color(0xFF52B788);
  static const Color _surfaceLight = Color(0xFFF8F9FA);
  static const Color _backgroundLight = Color(0xFFFFFFFF);
  static const Color _onSurfaceLight = Color(0xFF1A1A2E);

  static const Color _primaryDark = Color(0xFF52B788);
  static const Color _secondaryDark = Color(0xFF40916C);
  static const Color _surfaceDark = Color(0xFF1A1A2E);
  static const Color _backgroundDark = Color(0xFF0D1117);
  static const Color _onSurfaceDark = Color(0xFFE8F5E9);

  static const Color _error = Color(0xFFD62828);
  static const Color _warning = Color(0xFFF4A261);
  static const Color _info = Color(0xFF457B9D);

  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: const ColorScheme.light(
        primary: _primaryLight,
        secondary: _secondaryLight,
        surface: _surfaceLight,
        error: _error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _onSurfaceLight,
      ),
      scaffoldBackgroundColor: _backgroundLight,
      textTheme: _buildTextTheme(base.textTheme, _onSurfaceLight),
      appBarTheme: AppBarTheme(
        backgroundColor: _backgroundLight,
        foregroundColor: _onSurfaceLight,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: _onSurfaceLight,
        ),
      ),
      cardTheme: CardThemeData(
        color: _surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryLight, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _error),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryLight,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      extensions: const [DiaryColors.light],
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: const ColorScheme.dark(
        primary: _primaryDark,
        secondary: _secondaryDark,
        surface: _surfaceDark,
        error: _error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: _onSurfaceDark,
      ),
      scaffoldBackgroundColor: _backgroundDark,
      textTheme: _buildTextTheme(base.textTheme, _onSurfaceDark),
      appBarTheme: AppBarTheme(
        backgroundColor: _backgroundDark,
        foregroundColor: _onSurfaceDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: _onSurfaceDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: _surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryDark, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryDark,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      extensions: const [DiaryColors.dark],
    );
  }

  static TextTheme _buildTextTheme(TextTheme base, Color color) {
    return GoogleFonts.interTextTheme(base).copyWith(
      displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: color),
      displayMedium: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w600, color: color),
      headlineLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: color),
      headlineMedium: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: color),
      titleLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: color),
      titleMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: color),
      bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: color),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: color),
      bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: color.withOpacity(0.7)),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: color),
    );
  }
}

/// Extension de colors personalitzats per al diari
@immutable
class DiaryColors extends ThemeExtension<DiaryColors> {
  final Color timelineLine;
  final Color noteCard;
  final Color photoCard;
  final Color gpsCard;
  final Color tagBackground;

  const DiaryColors._internal({
    required this.timelineLine,
    required this.noteCard,
    required this.photoCard,
    required this.gpsCard,
    required this.tagBackground,
  });

  static const DiaryColors light = DiaryColors._internal(
    timelineLine: Color(0xFFD1E7DD),
    noteCard: Color(0xFFF0F7FF),
    photoCard: Color(0xFFFFF8F0),
    gpsCard: Color(0xFFF0FFF4),
    tagBackground: Color(0xFFE8F5E9),
  );

  static const DiaryColors dark = DiaryColors._internal(
    timelineLine: Color(0xFF2D4A3E),
    noteCard: Color(0xFF1E2A3A),
    photoCard: Color(0xFF2A2420),
    gpsCard: Color(0xFF1A2E20),
    tagBackground: Color(0xFF1A2E1A),
  );

  @override
  DiaryColors copyWith({
    Color? timelineLine,
    Color? noteCard,
    Color? photoCard,
    Color? gpsCard,
    Color? tagBackground,
  }) {
    return DiaryColors._internal(
      timelineLine: timelineLine ?? this.timelineLine,
      noteCard: noteCard ?? this.noteCard,
      photoCard: photoCard ?? this.photoCard,
      gpsCard: gpsCard ?? this.gpsCard,
      tagBackground: tagBackground ?? this.tagBackground,
    );
  }

  @override
  DiaryColors lerp(DiaryColors? other, double t) {
    if (other is! DiaryColors) return this;
    return DiaryColors._internal(
      timelineLine: Color.lerp(timelineLine, other.timelineLine, t)!,
      noteCard: Color.lerp(noteCard, other.noteCard, t)!,
      photoCard: Color.lerp(photoCard, other.photoCard, t)!,
      gpsCard: Color.lerp(gpsCard, other.gpsCard, t)!,
      tagBackground: Color.lerp(tagBackground, other.tagBackground, t)!,
    );
  }
}

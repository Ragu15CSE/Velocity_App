import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  static TextStyle scoreDisplay({Color color = AppColors.primary, double fontSize = 36}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.1,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Roboto',
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.1,
      );
    }
  }

  static TextStyle headlineXl({Color color = AppColors.primary, double fontSize = 32}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Poppins',
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
      );
    }
  }

  static TextStyle headlineLg({Color color = AppColors.primary, double fontSize = 24}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Poppins',
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
      );
    }
  }

  static TextStyle headlineMd({Color color = AppColors.primary, double fontSize = 18, FontWeight fontWeight = FontWeight.w700}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: -0.2,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Poppins',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      );
    }
  }

  static TextStyle bodyLg({Color color = AppColors.onSurface, double fontSize = 16}) {
    try {
      return GoogleFonts.chivo(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.4,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Inter',
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.4,
      );
    }
  }

  static TextStyle bodyMd({Color color = AppColors.onSurface, double fontSize = 14, FontWeight fontWeight = FontWeight.w400}) {
    try {
      return GoogleFonts.chivo(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.35,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Inter',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.35,
      );
    }
  }

  static TextStyle bodySm({Color color = AppColors.onSurfaceVariant, double fontSize = 12}) {
    try {
      return GoogleFonts.chivo(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        height: 1.3,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Inter',
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
      );
    }
  }

  static TextStyle labelLg({Color color = AppColors.primary, double fontSize = 13, FontWeight fontWeight = FontWeight.w600}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: 0.4,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Inter',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      );
    }
  }

  static TextStyle labelMd({Color color = AppColors.onSurfaceVariant, double fontSize = 11, FontWeight fontWeight = FontWeight.w600, bool uppercase = false}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: uppercase ? 0.8 : 0.4,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Roboto',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: uppercase ? 0.8 : 0.4,
      );
    }
  }

  static TextStyle labelSm({Color color = AppColors.onSurfaceVariant, double fontSize = 10, FontWeight fontWeight = FontWeight.w700, bool uppercase = true}) {
    try {
      return GoogleFonts.spaceGrotesk(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: uppercase ? 1.0 : 0.3,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: 'Roboto',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: uppercase ? 1.0 : 0.3,
      );
    }
  }
}

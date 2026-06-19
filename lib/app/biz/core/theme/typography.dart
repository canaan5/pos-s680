import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  // Font Families
  static const String fontPath = 'Inter';
  static const String clashDisplay = 'ClashDisplay';

  // Display Styles
  static final TextStyle displayLgBold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 52,
    fontWeight: FontWeight.w700,
    height: 68 / 52,
    letterSpacing: -0.48,
  );

  static final TextStyle displayMdBold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 60 / 48,
    letterSpacing: -0.48,
  );

  static final TextStyle displaySmBold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 54 / 44,
    letterSpacing: -0.48,
  );

  // Heading Styles
  static final TextStyle headingH5Bold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    letterSpacing: -0.48,
  );

  static final TextStyle headingH5Medium = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    height: 32 / 24,
    letterSpacing: -0.48,
  );

  static final TextStyle headingH6Bold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
    letterSpacing: -0.48,
  );

  static final TextStyle headingH4 = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
    letterSpacing: -0.48,
  );

  static final TextStyle headingH7 = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.5,
    letterSpacing: -0.48,
  );

  // Backward Compatibility (ClashDisplay)
  static final TextStyle clashDisplayH1 = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 40 / 32,
    letterSpacing: -0.48,
  );

  static final TextStyle clashDisplayH2 = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 36 / 28,
    letterSpacing: -0.48,
  );

  static final TextStyle clashDisplayH5 = headingH5Bold;
  static final TextStyle clashDisplayH6 = headingH6Bold;

  // Aliases for inconsistent naming
  static final TextStyle headingH3 = clashDisplayH2; // Approx mapping
  static final TextStyle headingH5 = headingH5Bold;
  static final TextStyle headingH6 = headingH6Bold;

  // Body Styles (Inter as fallback for Neue Montreal)
  static final TextStyle bodyXLBold = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.5,
    letterSpacing: -0.20,
  );

  static final TextStyle bodyLgRegular = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: -0.20,
  );

  static final TextStyle bodyLgMedium = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.5,
    letterSpacing: -0.20,
  );

  static final TextStyle bodyLgBold = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.5,
    letterSpacing: -0.20,
  );

  static final TextStyle bodyMdRegular = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: -0.20, // Letter spacing/Body/Default
  );

  static final TextStyle bodyMdMedium = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
    letterSpacing: -0.20,
  );

  static final TextStyle bodyMdBold = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 24 / 16,
    letterSpacing: -0.20,
  );

  static final TextStyle bodySmRegular = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0,
  );

  static final TextStyle bodySmMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
    letterSpacing: 0,
  );

  static final TextStyle bodySmBold = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 20 / 14,
    letterSpacing: 0,
  );

  static final TextStyle bodyXsBold = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 20 / 12,
    letterSpacing: 0,
  );

  static final TextStyle bodyXsMedium = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 20 / 12,
    letterSpacing: 0,
  );

  static final TextStyle bodyXsRegular = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 20 / 12,
    letterSpacing: 0,
  );

  static final TextStyle bodyXxsRegular = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 20 / 12,
    letterSpacing: 0,
  );

  static final TextStyle headingH4Bold = TextStyle(
    fontFamily: clashDisplay,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
    letterSpacing: -0.48,
  );
}

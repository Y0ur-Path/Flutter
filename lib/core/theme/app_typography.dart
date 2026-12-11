import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Cairo for UI (Arabic-first), Inter (tabular) for numerics.
class AppTypography {
  AppTypography._();

  static TextStyle _cairo(double size, FontWeight w, Color c, {double h = 1.45}) =>
      GoogleFonts.cairo(fontSize: size, fontWeight: w, color: c, height: h);

  static TextStyle headlineXl(Color c) => _cairo(28, FontWeight.w700, c, h: 1.36);
  static TextStyle headlineLg(Color c) => _cairo(24, FontWeight.w700, c, h: 1.42);
  static TextStyle headlineMd(Color c) => _cairo(20, FontWeight.w700, c, h: 1.5);
  static TextStyle titleSm(Color c) => _cairo(18, FontWeight.w600, c);
  static TextStyle bodyLg(Color c) => _cairo(16, FontWeight.w400, c, h: 1.6);
  static TextStyle bodyMd(Color c) => _cairo(14, FontWeight.w400, c, h: 1.55);
  static TextStyle labelMd(Color c) => _cairo(14, FontWeight.w600, c, h: 1.45);
  static TextStyle captionSm(Color c) => _cairo(12, FontWeight.w500, c, h: 1.5);

  static TextStyle numeric(Color c, {double size = 16, FontWeight w = FontWeight.w600}) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        color: c,
        height: 1.25,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
        displayLarge: headlineXl(primary),
        headlineLarge: headlineXl(primary),
        headlineMedium: headlineLg(primary),
        headlineSmall: headlineMd(primary),
        titleLarge: headlineMd(primary),
        titleMedium: titleSm(primary),
        titleSmall: labelMd(primary),
        bodyLarge: bodyLg(primary),
        bodyMedium: bodyMd(primary),
        bodySmall: captionSm(secondary),
        labelLarge: labelMd(primary),
        labelMedium: labelMd(primary),
        labelSmall: captionSm(secondary),
      );
}

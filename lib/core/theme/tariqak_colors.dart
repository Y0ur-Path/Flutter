import 'package:flutter/material.dart';

/// Semantic design tokens from the Stitch "Tariqak Automotive Mobility" system.
@immutable
class TariqakColors extends ThemeExtension<TariqakColors> {
  const TariqakColors({
    required this.navy,
    required this.navyPressed,
    required this.electricBlue,
    required this.teal,
    required this.accentPurple,
    required this.sosRed,
    required this.sosTint,
    required this.successGreen,
    required this.successTint,
    required this.warningAmber,
    required this.warningTint,
    required this.vodafoneRed,
    required this.vodafoneBg,
    required this.cashGreen,
    required this.cashBg,
    required this.scaffoldBg,
    required this.cardBg,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.ctaBg,
    required this.ctaFg,
    required this.shadow,
  });

  final Color navy;
  final Color navyPressed;
  final Color electricBlue;
  final Color teal;
  final Color accentPurple;
  final Color sosRed;
  final Color sosTint;
  final Color successGreen;
  final Color successTint;
  final Color warningAmber;
  final Color warningTint;
  final Color vodafoneRed;
  final Color vodafoneBg;
  final Color cashGreen;
  final Color cashBg;
  final Color scaffoldBg;
  final Color cardBg;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color ctaBg;
  final Color ctaFg;
  final Color shadow;

  static const light = TariqakColors(
    navy: Color(0xFF0B1F3A),
    navyPressed: Color(0xFF132B4F),
    electricBlue: Color(0xFF1E88FF),
    teal: Color(0xFF14A3A3),
    accentPurple: Color(0xFF7A4DFF),
    sosRed: Color(0xFFE53935),
    sosTint: Color(0xFFFDECEC),
    successGreen: Color(0xFF2E9E5B),
    successTint: Color(0xFFEAF6EE),
    warningAmber: Color(0xFFF5A623),
    warningTint: Color(0xFFFFF6E5),
    vodafoneRed: Color(0xFFE60000),
    vodafoneBg: Color(0xFFFDE8E8),
    cashGreen: Color(0xFF1B8342),
    cashBg: Color(0xFFEAF6EE),
    scaffoldBg: Color(0xFFF5F8FC),
    cardBg: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEEF4FF),
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0B1F3A),
    textSecondary: Color(0xFF5B6B80),
    ctaBg: Color(0xFF0B1F3A),
    ctaFg: Color(0xFFFFFFFF),
    shadow: Color(0xFF0B1F3A),
  );

  static const dark = TariqakColors(
    navy: Color(0xFF162B47),
    navyPressed: Color(0xFF1F3B61),
    electricBlue: Color(0xFF3B9EFF),
    teal: Color(0xFF26C6C6),
    accentPurple: Color(0xFF9B7BFF),
    sosRed: Color(0xFFFF5252),
    sosTint: Color(0xFF331518),
    successGreen: Color(0xFF3CC47C),
    successTint: Color(0xFF102B1E),
    warningAmber: Color(0xFFFFB74D),
    warningTint: Color(0xFF2E2210),
    vodafoneRed: Color(0xFFFF6B6B),
    vodafoneBg: Color(0xFF331417),
    cashGreen: Color(0xFF4ADE80),
    cashBg: Color(0xFF112B1C),
    scaffoldBg: Color(0xFF07111F),
    cardBg: Color(0xFF0F1F35),
    surfaceElevated: Color(0xFF162B47),
    border: Color(0xFF1E3554),
    textPrimary: Color(0xFFF1F5FA),
    textSecondary: Color(0xFF94A6BE),
    ctaBg: Color(0xFF1E88FF),
    ctaFg: Color(0xFFFFFFFF),
    shadow: Color(0xFF000000),
  );

  @override
  TariqakColors copyWith() => this;

  @override
  TariqakColors lerp(ThemeExtension<TariqakColors>? other, double t) {
    if (other is! TariqakColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension TariqakThemeX on BuildContext {
  TariqakColors get colors => Theme.of(this).extension<TariqakColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get isAr => Directionality.of(this) == TextDirection.rtl;

  /// Inline bilingual helper: `context.tr('مرحبا', 'Hello')`.
  String tr(String ar, String en) => isAr ? ar : en;
}

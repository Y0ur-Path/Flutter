import 'package:flutter/material.dart';

import 'app_typography.dart';
import 'tariqak_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(TariqakColors.light, Brightness.light);
  static ThemeData get dark => _build(TariqakColors.dark, Brightness.dark);

  static ThemeData _build(TariqakColors c, Brightness b) {
    final scheme = ColorScheme.fromSeed(
      seedColor: TariqakColors.light.navy,
      brightness: b,
    ).copyWith(
      primary: b == Brightness.light ? c.navy : c.electricBlue,
      onPrimary: Colors.white,
      secondary: c.electricBlue,
      tertiary: c.teal,
      error: c.sosRed,
      surface: c.cardBg,
      onSurface: c.textPrimary,
      outline: c.border,
    );
    final text = AppTypography.textTheme(c.textPrimary, c.textSecondary);
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.border),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.scaffoldBg,
      textTheme: text,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.scaffoldBg,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleSm(c.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: c.cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.cardBg,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 16),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.electricBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.sosRed),
        ),
        hintStyle: AppTypography.bodyMd(c.textSecondary),
        labelStyle: AppTypography.bodyMd(c.textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: c.ctaBg,
          foregroundColor: c.ctaFg,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: AppTypography.labelMd(c.ctaFg).copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.navy,
        contentTextStyle: AppTypography.bodyMd(Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.cardBg,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.cardBg,
        indicatorColor: c.electricBlue.withValues(alpha: 0.14),
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => AppTypography.captionSm(
            s.contains(WidgetState.selected) ? c.electricBlue : c.textSecondary)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? c.electricBlue : c.textSecondary)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : c.textSecondary),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? c.electricBlue : c.border),
      ),
    );
  }
}

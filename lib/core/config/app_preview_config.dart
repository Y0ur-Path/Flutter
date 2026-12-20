import 'package:flutter/material.dart';

/// Non-destructive staged preview modes for presenting subsets of the app.
enum PreviewStage {
  /// Full app with all 31 screens and bottom navigation.
  full,

  /// Screens 01-06: Splash, Role Selection, Onboarding, Login, OTP, Home.
  first6,

  /// Screens 01-12: Adds Location, Review, Radar, Offers List, Tracking, Payment.
  first12,
}

/// Non-destructive preview configuration.
/// Set [stage] to [PreviewStage.full] to restore the full 31-screen app.
class AppPreviewConfig {
  AppPreviewConfig._();

  static const PreviewStage stage = PreviewStage.first12;

  static bool get showOnlyFirstSixScreens => stage == PreviewStage.first6;
  static bool get showOnlyFirstTwelveScreens => stage == PreviewStage.first12;
  static bool get isPreviewMode => stage != PreviewStage.full;
  static bool get hideBottomNav => isPreviewMode;

  static void showNextStageMessage(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            isAr
                ? 'هذه الشاشة قيد التجهيز ضمن المرحلة القادمة للعرض الكامل'
                : 'This screen is part of the next full-preview stage',
          ),
        ),
      );
  }
}

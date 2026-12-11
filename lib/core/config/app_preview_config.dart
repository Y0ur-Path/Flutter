import 'package:flutter/material.dart';

/// Non-destructive preview configuration.
/// Set [showOnlyFirstSixScreens] to `false` to restore the full 31-screen app.
class AppPreviewConfig {
  AppPreviewConfig._();

  static const bool showOnlyFirstSixScreens = true;

  static void showNextStageMessage(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isAr
                ? 'هذه الشاشة قيد التجهيز ضمن المرحلة القادمة للعرض الكامل'
                : 'This screen is part of the next full-preview stage',
          ),
        ),
      );
  }
}

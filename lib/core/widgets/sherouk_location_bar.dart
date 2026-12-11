import 'package:flutter/material.dart';

import '../constants/sherouk.dart';
import '../theme/app_typography.dart';
import '../theme/tariqak_colors.dart';

class SheroukLocationBar extends StatelessWidget {
  const SheroukLocationBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.captionAr = 'موقعك الحالي',
    this.captionEn = 'Current location',
  });

  final Landmark selected;
  final ValueChanged<Landmark> onSelected;
  final String captionAr;
  final String captionEn;

  Future<void> _openPicker(BuildContext context) async {
    final c = context.colors;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ctx.tr('اختر موقعك في مدينة الشروق', 'Select El Sherouk Location'),
                  style: AppTypography.headlineMd(c.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  ctx.tr('تغطية فورية لأحياء الشروق ومحاور طريق السويس', 'Instant coverage across El Sherouk & Suez Rd'),
                  style: AppTypography.bodyMd(c.textSecondary),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: Sherouk.districts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final item = Sherouk.districts[i];
                      final active = item.ar == selected.ar;
                      return Material(
                        color: active ? c.surfaceElevated : c.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            onSelected(item);
                            Navigator.of(ctx).pop();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: active ? c.electricBlue : c.border),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.location_on, color: active ? c.electricBlue : c.textSecondary, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    ctx.tr(item.ar, item.en),
                                    style: AppTypography.labelMd(c.textPrimary),
                                  ),
                                ),
                                if (active) Icon(Icons.check_circle, color: c.electricBlue, size: 20),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openPicker(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.border),
            boxShadow: [
              BoxShadow(
                color: c.shadow.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.electricBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.location_on, color: c.electricBlue, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(context.tr(captionAr, captionEn), style: AppTypography.captionSm(c.textSecondary)),
                    Text(
                      context.tr(selected.ar, selected.en),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMd(c.textPrimary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/sos_cubit.dart';

class SosStep1TypeScreen extends StatelessWidget {
  const SosStep1TypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<SosCubit>().state;
    final cubit = context.read<SosCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('طوارئ على الطريق • خطوة 1', 'Roadside SOS • Step 1'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.sosTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.sosRed.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.my_location, color: c.sosRed, size: 20),
                        const SizedBox(width: 8),
                        Text(context.tr('تم تحديد موقعك بدقة عالية', 'High-Accuracy GPS Locked'), style: AppTypography.labelMd(c.sosRed)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(state.locationLabel, style: AppTypography.bodyMd(c.textPrimary)),
                    Text(
                      context.tr('فريق التدخل السريع والأوناش على أهبة الاستعداد 24/7', 'Rapid rescue & hydraulic winches ready 24/7'),
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('اختر نوع البلاغ للتحرك الفوري (بنقرة واحدة)', 'Select Breakdown Type (1-Tap)'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: SosBreakdown.values.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (_, i) {
                  final b = SosBreakdown.values[i];
                  final active = state.breakdown == b;
                  return Material(
                    color: active ? c.sosTint : c.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => cubit.selectBreakdown(b),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: active ? c.sosRed : c.border, width: active ? 2 : 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(b.icon(), color: active ? c.sosRed : c.electricBlue, size: 26),
                                const Spacer(),
                                if (active) Icon(Icons.check_circle, color: c.sosRed, size: 20),
                              ],
                            ),
                            const Spacer(),
                            Text(context.tr(b.titleAr(), b.titleEn()), style: AppTypography.labelMd(c.textPrimary).copyWith(fontSize: 13)),
                            Text(b.etaBadgeAr(), style: AppTypography.captionSm(active ? c.sosRed : c.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (state.breakdown == SosBreakdown.fuel) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.warningTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.warningAmber.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_gas_station, color: c.warningAmber),
                          const SizedBox(width: 8),
                          Text(context.tr('حدد نوع وكمية البنزين المطلوبة', 'Select Fuel Grade & Volume'), style: AppTypography.labelMd(c.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final o in [92, 95])
                            ChoiceChip(
                              label: Text(context.tr('بنزين $o', 'Octane $o')),
                              selected: state.fuelOctane == o,
                              onSelected: (_) => cubit.setFuelOptions(octane: o),
                            ),
                          for (final l in [10, 20])
                            ChoiceChip(
                              label: Text(context.tr('$l لتر', '${l}L')),
                              selected: state.fuelLiters == l,
                              onSelected: (_) => cubit.setFuelOptions(liters: l),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              // Official Egyptian emergency hotlines
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.warningTint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.warningAmber.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('أنت في خطر أو على طريق سريع؟', 'In immediate danger on highway?'), style: AppTypography.labelMd(c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(context.tr('اتصل مباشرة بغرف العمليات الرسمية المصرية:', 'Direct dial Egyptian emergency operations:'), style: AppTypography.captionSm(c.textSecondary)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Launchers.call(context, Sherouk.emergencyTraffic),
                            icon: Icon(Icons.local_police, size: 17, color: c.sosRed),
                            label: Text(context.tr('مرور السويس (128)', 'Traffic (128)')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Launchers.call(context, Sherouk.emergencyPolice),
                            icon: Icon(Icons.headset_mic, size: 17, color: c.sosRed),
                            label: Text(context.tr('النجدة (16000)', 'Police (16000)')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakSosButton(
                label: context.tr('متابعة طلب النجدة الفوري (1-Tap)', 'Continue Instant SOS'),
                pulse: true,
                onPressed: () => context.push(AppRoutes.sosStep2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

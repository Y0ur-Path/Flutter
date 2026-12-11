import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../cubit/provider_cubit.dart';

class ProviderServicesScreen extends StatelessWidget {
  const ProviderServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProviderCubit>().state;
    final cubit = context.read<ProviderCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('إدارة الخدمات والأسعار', 'Services & Pricing'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(context.tr('نطاق التغطية الميدانية', 'Coverage Radius'), style: AppTypography.labelMd(c.textPrimary)),
                      const Spacer(),
                      Text('${state.coverageRadiusKm.round()} ${context.tr('كم', 'km')}', style: AppTypography.numeric(c.electricBlue, size: 16)),
                    ],
                  ),
                  Slider(min: 1, max: 25, divisions: 24, value: state.coverageRadiusKm, activeColor: c.electricBlue, onChanged: cubit.setRadius),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...state.services.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                  child: Row(
                    children: [
                      Switch(value: s.enabled, onChanged: (v) => cubit.toggleService(s.id, v)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.titleAr, style: AppTypography.labelMd(c.textPrimary)),
                            Text(s.subtitleAr, style: AppTypography.captionSm(c.textSecondary)),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => cubit.updateServicePrice(s.id, (s.price - 10).clamp(50, 2000)),
                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                          ),
                          Text('${s.price}', style: AppTypography.numeric(c.electricBlue, size: 15, w: FontWeight.w700)),
                          IconButton(
                            onPressed: () => cubit.updateServicePrice(s.id, (s.price + 10).clamp(50, 2000)),
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
            if (state.emergencyFuelEnabled) ...[
              const SizedBox(height: 6),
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
                        Icon(Icons.local_gas_station, color: c.warningAmber, size: 20),
                        const SizedBox(width: 8),
                        Text(context.tr('إعدادات خدمة بنزين الطوارئ', 'Emergency Fuel Config'), style: AppTypography.labelMd(c.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('حدد أنواع الوقود المتاحة وأقصى سعة لجالون الأمان المعتمد:', 'Select supported fuel grades and safety jerrycan capacity:'),
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: Text(context.tr('بنزين 92', 'Octane 92')),
                          selected: state.supportsOctane92,
                          onSelected: (v) => cubit.setFuelCapabilities(octane92: v),
                        ),
                        FilterChip(
                          label: Text(context.tr('بنزين 95', 'Octane 95')),
                          selected: state.supportsOctane95,
                          onSelected: (v) => cubit.setFuelCapabilities(octane95: v),
                        ),
                        for (final l in [10, 20, 30])
                          ChoiceChip(
                            label: Text(context.tr('سعة $l لتر', '${l}L Cap')),
                            selected: state.maxFuelLiters == l,
                            onSelected: (_) => cubit.setFuelCapabilities(maxLiters: l),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

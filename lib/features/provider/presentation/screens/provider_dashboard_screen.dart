import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/provider_cubit.dart';

class ProviderDashboardScreen extends StatelessWidget {
  const ProviderDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProviderCubit>().state;
    final cubit = context.read<ProviderCubit>();
    final alarmOn = context.watch<AuthCubit>().state.emergencyAlarmEnabled;
    final requests = state.filteredRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('لوحة تحكم مقدم الخدمة', 'Provider Dashboard')),
        actions: [
          Row(
            children: [
              Text(
                state.isOnline ? context.tr('متاح', 'Online') : context.tr('متوقف', 'Offline'),
                style: AppTypography.captionSm(state.isOnline ? c.successGreen : c.textSecondary).copyWith(fontWeight: FontWeight.w700),
              ),
              Switch(value: state.isOnline, onChanged: cubit.toggleOnline),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            // Online & Radar Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: state.isOnline ? c.successTint : c.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: state.isOnline ? c.successGreen.withValues(alpha: 0.35) : c.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.radar, color: state.isOnline ? c.successGreen : c.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isOnline
                              ? context.tr('أنت متصل الآن • جاهز لبلاغات الشروق', 'Online • Ready for Sherouk Dispatches')
                              : context.tr('أنت غير متاح مؤقتاً', 'You are currently offline'),
                          style: AppTypography.labelMd(c.textPrimary),
                        ),
                        Text(
                          context.tr('نطاق الاستكشاف: ${state.coverageRadiusKm.round()} كم (طريق السويس وأحياء الشروق)', 'Radar radius: ${state.coverageRadiusKm.round()} km'),
                          style: AppTypography.captionSm(c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Daily Shift Stats
            Row(
              children: [
                _ShiftStatCard(label: context.tr('الواردة', 'Incoming'), value: '${state.incomingCount}', sub: '+4', color: c.electricBlue),
                const SizedBox(width: 10),
                _ShiftStatCard(label: context.tr('المنفذة', 'Done'), value: '${state.completedToday}', sub: '100%', color: c.successGreen),
                const SizedBox(width: 10),
                _ShiftStatCard(label: context.tr('الأرباح', 'Earnings'), value: '${state.netEarningsToday}', sub: context.tr('ج.م', 'EGP'), color: c.teal),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text(context.tr('طلبات حية باللحظة الفعلية', 'Live Incoming Requests'), style: AppTypography.titleSm(c.textPrimary)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(999)),
                  child: Text(context.tr('تحديث تلقائي', 'Auto Sync'), style: AppTypography.captionSm(c.electricBlue)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in [
                    ('all', context.tr('الكل', 'All')),
                    ('emergency', context.tr('طوارئ 🚨', 'Emergency 🚨')),
                    ('fuel', context.tr('بنزين طوارئ ⛽', 'Emergency Fuel ⛽')),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(f.$2, style: AppTypography.captionSm(state.requestFilter == f.$1 ? Colors.white : c.textPrimary)),
                        selected: state.requestFilter == f.$1,
                        selectedColor: f.$1 == 'fuel' ? c.warningAmber : (f.$1 == 'emergency' ? c.sosRed : c.electricBlue),
                        backgroundColor: c.cardBg,
                        side: BorderSide(color: c.border),
                        onSelected: (_) => cubit.setRequestFilter(f.$1),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ...requests.map((r) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: r.isEmergencyFuel ? c.warningAmber : (r.isEmergency ? c.sosRed : c.border),
                      width: r.isEmergency ? 1.6 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: r.isEmergencyFuel ? c.warningTint : (r.isEmergency ? c.sosTint : c.surfaceElevated),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              r.isEmergencyFuel
                                  ? '⛽ ${r.categoryAr}'
                                  : (r.isEmergency ? '🚨 ${r.categoryAr}' : r.categoryAr),
                              style: AppTypography.captionSm(
                                r.isEmergencyFuel ? c.warningAmber : (r.isEmergency ? c.sosRed : c.electricBlue),
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const Spacer(),
                          Text(r.timeAgoAr, style: AppTypography.captionSm(c.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(r.titleAr, style: AppTypography.titleSm(c.textPrimary)),
                      if (r.isEmergencyFuel) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            context.tr(
                              '⛽ بنزين ${r.fuelOctane} • ${r.fuelLiters} لتر • جالون أمان + إيصال محطة',
                              '⛽ Octane ${r.fuelOctane} • ${r.fuelLiters}L • Safety Jerrycan',
                            ),
                            style: AppTypography.captionSm(c.textPrimary).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text('${r.locationAr} • ${r.landmarkAr}', style: AppTypography.captionSm(c.textSecondary)),
                      const SizedBox(height: 6),
                      Text(
                        '${r.vehicleName} • ${context.tr('المسافة', 'Dist')}: ${r.distanceKm} ${context.tr('كم', 'km')}',
                        style: AppTypography.captionSm(c.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text('"${r.noteAr}"', style: AppTypography.bodyMd(c.textSecondary)),
                      const SizedBox(height: 12),
                      if (r.accepted)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: c.successGreen, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                context.tr('تم قبول الطلب بسعر ${r.offerSubmittedPrice} ج.م', 'Accepted at ${r.offerSubmittedPrice} EGP'),
                                style: AppTypography.captionSm(c.successGreen).copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: TariqakPrimaryButton(
                                label: r.offerSubmittedPrice != null
                                    ? context.tr('تم إرسال عرض (${r.offerSubmittedPrice} ج.م)', 'Offered (${r.offerSubmittedPrice} EGP)')
                                    : context.tr('تفاصيل وتقديم عرض', 'Details & Offer'),
                                background: r.isEmergency ? c.sosRed : c.ctaBg,
                                onPressed: () => context.push(AppRoutes.providerRequest(r.id)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => cubit.dismissRequest(r.id),
                              icon: Icon(Icons.close, color: c.textSecondary),
                            ),
                          ],
                        ),
                    ],
                  ),
                )),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  Icon(alarmOn ? Icons.volume_up : Icons.volume_off, color: c.electricBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr('منبه الطوارئ مفعّل: رنين واهتزاز فور صدور طلب جديد', 'Emergency siren enabled for new dispatches'),
                      style: AppTypography.captionSm(c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShiftStatCard extends StatelessWidget {
  const _ShiftStatCard({required this.label, required this.value, required this.sub, required this.color});
  final String label;
  final String value;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.captionSm(c.textSecondary)),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.numeric(color, size: 20, w: FontWeight.w800)),
            Text(sub, style: AppTypography.captionSm(c.textSecondary).copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

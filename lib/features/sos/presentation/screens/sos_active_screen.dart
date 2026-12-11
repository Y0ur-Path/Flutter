import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/sos_cubit.dart';

class SosActiveScreen extends StatelessWidget {
  const SosActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<SosCubit>().state;
    final isFuel = state.breakdown == SosBreakdown.fuel;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('استغاثة نشطة: النجدة في الطريق', 'Active SOS: Rescue En Route'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.sosRed,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(color: c.sosRed.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(isFuel ? Icons.local_gas_station : Icons.emergency, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isFuel
                                ? context.tr('بنزين الطوارئ (${state.fuelOctane} • ${state.fuelLiters} لتر) في الطريق!', 'Emergency Fuel (${state.fuelOctane} • ${state.fuelLiters}L) En Route!')
                                : context.tr('المساعدة في طريقها إليك الآن!', 'Rescue is on the way!'),
                            style: AppTypography.titleSm(Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('الوصول المتوقع: ${state.etaMinutes} دقائق (المسافة ${state.distanceKm} كم)', 'ETA: ${state.etaMinutes} min (${state.distanceKm} km)'),
                      style: AppTypography.bodyMd(Colors.white.withValues(alpha: 0.94)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SheroukMap(
                center: state.winchPos,
                zoom: 13.8,
                height: 215,
                polylines: [Polyline(points: [state.winchPos, state.location], color: c.sosRed, strokeWidth: 4)],
                markers: [
                  SheroukMap.pin(state.location, Icons.fmd_bad, c.sosRed, size: 36),
                  SheroukMap.pin(state.winchPos, isFuel ? Icons.local_gas_station : Icons.rv_hookup, c.electricBlue, size: 36),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(child: Text(state.driverName, style: AppTypography.titleSm(c.textPrimary))),
                                  const SizedBox(width: 4),
                                  Icon(Icons.verified, size: 17, color: c.electricBlue),
                                ],
                              ),
                              Text(
                                '★ ${state.driverRating} (${state.driverReviews}) • ${isFuel ? context.tr('دورية توصيل وقود معتمدة بجالون أمان', 'Certified Fuel Patrol') : context.tr('ونش إنقاذ هيدروليك معتمد', 'Verified Hydraulic Winch')}',
                                style: AppTypography.captionSm(c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    EgyptianPlate(letters: state.winchPlateLetters, numbers: state.winchPlateNumbers, scale: 0.9),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TariqakPrimaryButton(
                            label: context.tr('اتصال مباشر', 'Call Driver'),
                            icon: Icons.call,
                            onPressed: () => Launchers.call(context, '+201098765432'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TariqakSecondaryButton(
                            label: context.tr('مشاركة الموقع', 'Share GPS'),
                            icon: Icons.share_location,
                            height: 56,
                            onPressed: () => Launchers.copy(
                              context,
                              'SOS Tariqak: https://maps.google.com/?q=${state.location.latitude},${state.location.longitude}',
                              message: context.tr('تم نسخ رابط موقعك لمشاركته مع العائلة', 'Live GPS link copied'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.warningAmber.withValues(alpha: 0.4))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.health_and_safety, color: c.warningAmber),
                        const SizedBox(width: 8),
                        Text(context.tr('إرشادات الأمان والسلامة الفورية:', 'Immediate Safety Guidelines:'), style: AppTypography.labelMd(c.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _SafetyItem(context.tr('ارتدِ السترة العاكسة الفسفورية فور النزول من المركبة.', 'Wear a reflective vest if exiting the vehicle.')),
                    _SafetyItem(context.tr('قف وانتظر خلف حاجز الطريق بعيداً عن مسار السير.', 'Stand safely behind the roadside barrier.')),
                    _SafetyItem(context.tr('شغّل أضواء الانتظار الرباعية وضع مثلث التحذير.', 'Turn on hazard lights and place warning triangle.')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TariqakSecondaryButton(
                label: context.tr('تبديل أو الإبلاغ عن تأخير الوحدة', 'Report Delay / Switch Unit'),
                icon: Icons.swap_horiz,
                color: c.sosRed,
                onPressed: () => context.read<SosCubit>().switchWinch(),
              ),
              const SizedBox(height: 10),
              Center(
                child: TariqakGhostButton(
                  label: context.tr('إنهاء الاستغاثة والعودة للرئيسية', 'End SOS & Return Home'),
                  onPressed: () {
                    context.read<SosCubit>().clearSos();
                    context.go(AppRoutes.customerHome);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafetyItem extends StatelessWidget {
  const _SafetyItem(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: c.successGreen),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTypography.bodyMd(c.textPrimary))),
        ],
      ),
    );
  }
}

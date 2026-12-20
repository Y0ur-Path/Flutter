import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/constants/sherouk.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../../domain/offer_entity.dart';
import '../cubit/offers_cubit.dart';

class OffersRadarScreen extends StatefulWidget {
  const OffersRadarScreen({super.key, required this.orderId});
  final String orderId;

  @override
  State<OffersRadarScreen> createState() => _OffersRadarScreenState();
}

class _OffersRadarScreenState extends State<OffersRadarScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) context.read<OffersCubit>().revealAll();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _acceptOffer(OfferEntity offer) {
    final draft = context.read<BookingWizardCubit>().state;
    final cat = context.read<HomeCubit>().categoryById(draft.categoryId);
    context.read<OrdersCubit>().createFromOffer(
          orderId: widget.orderId,
          draft: draft,
          offer: offer,
          serviceTitleAr: cat.titleAr,
        );
    context.go(
      AppPreviewConfig.showOnlyFirstTwelveScreens
          ? AppRoutes.orderTrack(widget.orderId)
          : AppRoutes.offersAccepted(widget.orderId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<OffersCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('رادار البحث واستقبال العروض', 'Searching Nearby Providers'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                    child: Text(context.tr('بث الطلب نشط', 'Live Broadcast'), style: AppTypography.captionSm(c.successGreen)),
                  ),
                  const Spacer(),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(widget.orderId, style: AppTypography.numeric(c.electricBlue, size: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Map + concentric pulsing radar overlay
              Stack(
                alignment: Alignment.center,
                children: [
                  SheroukMap(
                    center: Sherouk.center,
                    zoom: 13.8,
                    height: 220,
                    showControls: false,
                    markers: [
                      SheroukMap.pin(Sherouk.center, Icons.directions_car, c.electricBlue, size: 34),
                      SheroukMap.pin(Sherouk.districts[2].pos, Icons.build_circle, c.teal, size: 28),
                      SheroukMap.pin(Sherouk.districts[4].pos, Icons.local_shipping, c.navy, size: 28),
                    ],
                  ),
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, _) => CustomPaint(
                        size: const Size(200, 200),
                        painter: _RadarPainter(_pulse.value, c.electricBlue),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.radar, color: c.electricBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('تم إشعار 7 فنيين معتمدين', '7 Verified Technicians Notified'), style: AppTypography.labelMd(c.textPrimary)),
                          Text(context.tr('في نطاق 5 كم بمدينة الشروق • < 60 ثانية', 'Within 5 km in El Sherouk • < 60s'), style: AppTypography.captionSm(c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(context.tr('العروض الواردة', 'Incoming Offers'), style: AppTypography.titleSm(c.textPrimary)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: c.electricBlue, borderRadius: BorderRadius.circular(999)),
                    child: Text('${state.visibleOffers.length}', style: AppTypography.numeric(Colors.white, size: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...state.visibleOffers.take(2).map(
                    (o) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(child: Text(o.providerName, style: AppTypography.labelMd(c.textPrimary))),
                                    const SizedBox(width: 4),
                                    Icon(Icons.verified, size: 16, color: c.electricBlue),
                                  ],
                                ),
                                Text(
                                  '★ ${o.rating} • ${context.tr('وصول ${o.etaMinutes} دقيقة', '${o.etaMinutes} min ETA')}',
                                  style: AppTypography.captionSm(c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${o.discountedPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 18, w: FontWeight.w700)),
                              TextButton(
                                onPressed: () => _acceptOffer(o),
                                child: Text(context.tr('قبول فوري', 'Accept')),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 8),
              TariqakPrimaryButton(
                label: context.tr('عرض كل العروض والمقارنة (${state.offers.length})', 'Compare All Offers (${state.offers.length})'),
                icon: Icons.compare_arrows,
                onPressed: () {
                  context.read<OffersCubit>().revealAll();
                  context.push(AppRoutes.offersList(widget.orderId));
                },
              ),
              const SizedBox(height: 10),
              TariqakSecondaryButton(
                label: context.tr('إلغاء طلب المساعدة', 'Cancel Request'),
                color: c.sosRed,
                onPressed: () => context.go(AppRoutes.customerHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.progress, this.color);
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    for (var i = 0; i < 3; i++) {
      final p = (progress + i / 3) % 1.0;
      final paint = Paint()
        ..color = color.withValues(alpha: (1 - p) * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, 18 + p * (size.width / 2 - 18), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.progress != progress;
}

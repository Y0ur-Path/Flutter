import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../../domain/offer_entity.dart';
import '../cubit/offers_cubit.dart';

class OffersListScreen extends StatelessWidget {
  const OffersListScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<OffersCubit>().state;
    final list = state.sortedOffers;

    void accept(OfferEntity o) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      final draft = context.read<BookingWizardCubit>().state;
      final cat = context.read<HomeCubit>().categoryById(draft.categoryId);
      context.read<OrdersCubit>().createFromOffer(
            orderId: orderId,
            draft: draft,
            offer: o,
            serviceTitleAr: cat.titleAr,
          );
      context.go(
        AppPreviewConfig.showOnlyFirstTwelveScreens
            ? AppRoutes.orderTrack(orderId)
            : AppRoutes.offersAccepted(orderId),
      );
    }

    final sorts = [
      (OfferSort.recommended, context.tr('الأفضل قيمة', 'Recommended')),
      (OfferSort.cheapest, context.tr('الأقل سعراً', 'Cheapest')),
      (OfferSort.fastest, context.tr('الأسرع وصولاً', 'Fastest')),
      (OfferSort.highestRated, context.tr('الأعلى تقييماً', 'Top Rated')),
      (OfferSort.nearest, context.tr('الأقرب مسافة', 'Nearest')),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('العروض المقدمة لطلبك', 'Offers Comparison'))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(999)),
                        child: Text(context.tr('وصلت ${list.length} عروض', '${list.length} Offers'), style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(orderId, style: AppTypography.numeric(c.textSecondary, size: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: sorts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final s = sorts[i];
                        final active = state.sort == s.$1;
                        return ChoiceChip(
                          label: Text(s.$2, style: AppTypography.captionSm(active ? Colors.white : c.textPrimary)),
                          selected: active,
                          selectedColor: c.electricBlue,
                          backgroundColor: c.cardBg,
                          side: BorderSide(color: active ? c.electricBlue : c.border),
                          onSelected: (_) => context.read<OffersCubit>().setSort(s.$1),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final o = list[i];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: o.isRecommended ? c.electricBlue : c.border, width: o.isRecommended ? 1.8 : 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (o.isRecommended) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: c.electricBlue.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                            child: Text(context.tr('الأفضل قيمة وتوصية', 'Recommended'), style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 8),
                        ],
                        Row(
                          children: [
                            Expanded(child: Text(o.providerName, style: AppTypography.titleSm(c.textPrimary))),
                            Icon(Icons.verified, size: 18, color: c.electricBlue),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '★ ${o.rating} (${o.reviewCount}) • ${o.distanceKm} ${context.tr('كم', 'km')} • ${context.tr('وصول ${o.etaMinutes} دقيقة', '${o.etaMinutes} min ETA')}',
                          style: AppTypography.captionSm(c.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text('${o.discountedPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 22, w: FontWeight.w700)),
                            if (o.discountedPrice < o.originalPrice) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${o.originalPrice}',
                                style: AppTypography.numeric(c.textSecondary, size: 14).copyWith(decoration: TextDecoration.lineThrough),
                              ),
                            ],
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(8)),
                              child: Text(context.tr('ضمان ${o.warrantyDays} أيام', '${o.warrantyDays}d Warranty'), style: AppTypography.captionSm(c.successGreen)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: o.paymentMethods.map((m) => PayBadge(m)).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TariqakPrimaryButton(
                                label: context.tr('قبول العرض', 'Accept Offer'),
                                onPressed: () => accept(o),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TariqakSecondaryButton(
                                label: context.tr('تفاوض على السعر', 'Negotiate'),
                                height: 56,
                                onPressed: () => AppPreviewConfig.showOnlyFirstTwelveScreens
                                    ? AppPreviewConfig.showNextStageMessage(context)
                                    : context.push(AppRoutes.offersNegotiate(orderId, o.id)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

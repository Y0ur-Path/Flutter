import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../cubit/offers_cubit.dart';

class NegotiationScreen extends StatefulWidget {
  const NegotiationScreen({super.key, required this.orderId, required this.offerId});
  final String orderId;
  final String offerId;

  @override
  State<NegotiationScreen> createState() => _NegotiationScreenState();
}

class _NegotiationScreenState extends State<NegotiationScreen> {
  int? _counterPrice;
  final _noteCtrl = TextEditingController();
  bool? _lastAccepted;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final offersCubit = context.watch<OffersCubit>();
    final offer = offersCubit.state.byId(widget.offerId) ?? offersCubit.state.offers.first;
    final proposed = _counterPrice ?? (offer.discountedPrice - 20).clamp(50, offer.originalPrice);

    final minSug = (offer.originalPrice * 0.75).round();
    final maxSug = (offer.originalPrice * 0.92).round();
    final highChance = proposed >= minSug;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('ورقة التفاوض السعري', 'Price Negotiation'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.handshake, color: c.electricBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('التفاوض مع: ${offer.providerName}', 'Negotiating with ${offer.providerName}'),
                            style: AppTypography.titleSm(c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '⭐ ${offer.rating} (${offer.reviewCount}) • ${context.tr('نسبة موافقته على التفاوض: ${offer.acceptanceRate}%', 'Acceptance rate: ${offer.acceptanceRate}%')}',
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('السعر الأصلي المعروض:', 'Original Offer:'), style: AppTypography.bodyMd(c.textSecondary)),
                        Text('${offer.originalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 17)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Interactive Price Stepper
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    Text(context.tr('حدد السعر المقابل المطلوب', 'Set Your Counter-Offer'), style: AppTypography.labelMd(c.textPrimary)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _counterPrice = (proposed - 5).clamp(40, offer.originalPrice)),
                          icon: const Icon(Icons.remove),
                        ),
                        const SizedBox(width: 24),
                        Text(
                          '$proposed ${context.tr('ج.م', 'EGP')}',
                          style: AppTypography.numeric(c.electricBlue, size: 28, w: FontWeight.w800),
                        ),
                        const SizedBox(width: 24),
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _counterPrice = (proposed + 5).clamp(40, offer.originalPrice)),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: highChance ? c.successTint : c.warningTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        highChance
                            ? context.tr('النطاق المقترح: $minSug - $maxSug ج.م • فرصة قبول عالية 🟢', 'Suggested: $minSug-$maxSug EGP • High chance 🟢')
                            : context.tr('عرض منخفض قليلاً • قد يطلب الفني تعديله', 'Low offer • Provider may counter'),
                        style: AppTypography.captionSm(highChance ? c.successGreen : c.warningAmber).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(context.tr('اقتراحات سريعة بنقرة واحدة:', 'One-tap quick prices:'), style: AppTypography.captionSm(c.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <int>{minSug, minSug + 5, minSug + 10, maxSug}.map((p) {
                  final active = proposed == p;
                  return ChoiceChip(
                    label: Text('$p ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(active ? Colors.white : c.textPrimary, size: 13)),
                    selected: active,
                    selectedColor: c.electricBlue,
                    onSelected: (_) => setState(() => _counterPrice = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('رسالة اختيارية للفني (اختياري)', 'Optional note to technician'),
                  hintText: context.tr('مكاني قريب جداً منك 5 دقائق', 'I am very close, 5 min away'),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr(
                  'متاح ${2 - offer.counterOfferCount} من 2 عرض مقابل لهذا الفني للحفاظ على جدية الطلب.',
                  '${2 - offer.counterOfferCount} of 2 counter-offers remaining for this provider.',
                ),
                style: AppTypography.captionSm(c.textSecondary),
              ),
              if (_lastAccepted == false) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    context.tr('رفض الفني هذا السعر المنخفض، جرب رفع العرض قليلاً.', 'Technician declined this low price. Try raising your offer.'),
                    style: AppTypography.captionSm(c.warningAmber).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('إرسال العرض المقابل ($proposed ج.م)', 'Send Counter-Offer ($proposed EGP)'),
                icon: Icons.send,
                onPressed: offer.counterOfferCount >= 2
                    ? null
                    : () {
                        final ok = context.read<OffersCubit>().submitCounterOffer(offer.id, proposed);
                        setState(() => _lastAccepted = ok);
                        if (ok) {
                          final updated = context.read<OffersCubit>().state.byId(offer.id) ?? offer;
                          final draft = context.read<BookingWizardCubit>().state;
                          final cat = context.read<HomeCubit>().categoryById(draft.categoryId);
                          context.read<OrdersCubit>().createFromOffer(
                                orderId: widget.orderId,
                                draft: draft,
                                offer: updated,
                                serviceTitleAr: cat.titleAr,
                              );
                          context.go(AppRoutes.offersAccepted(widget.orderId));
                        }
                      },
              ),
              const SizedBox(height: 10),
              TariqakSecondaryButton(
                label: context.tr('إلغاء والعودة للعروض الأصلية', 'Back to Offers'),
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../offers/presentation/cubit/offers_cubit.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../cubit/booking_wizard_cubit.dart';

class BookingStep4ReviewScreen extends StatefulWidget {
  const BookingStep4ReviewScreen({super.key});

  @override
  State<BookingStep4ReviewScreen> createState() => _BookingStep4ReviewScreenState();
}

class _BookingStep4ReviewScreenState extends State<BookingStep4ReviewScreen> {
  final _promoCtrl = TextEditingController();

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  void _broadcast() {
    final draft = context.read<BookingWizardCubit>().state;
    final orderId = context.read<OrdersCubit>().nextOrderId();
    context.read<OffersCubit>().startRadar(orderId, discountPercent: draft.discountPercent);
    context.go(AppRoutes.offersRadar(orderId));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final draft = context.watch<BookingWizardCubit>().state;
    final cubit = context.read<BookingWizardCubit>();
    final cat = context.read<HomeCubit>().categoryById(draft.categoryId);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppPreviewConfig.showOnlyFirstTwelveScreens
              ? context.tr('مراجعة وتأكيد الطلب', 'Review & Confirm')
              : context.tr('مراجعة وتأكيد الطلب • 4 من 4', 'Review & Confirm • Step 4/4'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: 1, minHeight: 5, borderRadius: BorderRadius.circular(999), color: c.successGreen, backgroundColor: c.border),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.successTint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.successGreen.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.sensors, color: c.successGreen),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('طلبك جاهز للبث المباشر', 'Ready to Broadcast Live'), style: AppTypography.labelMd(c.successGreen)),
                          Text(
                            context.tr('يوجد 7 فنيين متأهبين حالياً في محيط الشروق وسويس رود', '7 verified technicians nearby in Sherouk & Suez Rd'),
                            style: AppTypography.captionSm(c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Summary card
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
                        Text(context.tr('ملخص طلب المساعدة', 'Request Summary'), style: AppTypography.titleSm(c.textPrimary)),
                        const Spacer(),
                        TariqakGhostButton(
                          label: context.tr('تعديل', 'Edit'),
                          onPressed: () => AppPreviewConfig.showOnlyFirstTwelveScreens
                              ? context.pop()
                              : context.go(AppRoutes.requestStep1),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    _RowItem(icon: Icons.directions_car, label: context.tr('المركبة', 'Vehicle'), val: draft.vehicle?.displayName ?? 'كيا سيراتو 2021'),
                    _RowItem(icon: cat.icon, label: context.tr('نوع الخدمة', 'Service'), val: context.tr(cat.titleAr, cat.titleEn)),
                    _RowItem(icon: Icons.location_on, label: context.tr('الموقع', 'Location'), val: draft.districtAr),
                    _RowItem(
                      icon: Icons.electric_bolt,
                      label: context.tr('الموعد', 'Timing'),
                      val: draft.isImmediate ? context.tr('الآن فوراً (خلال 15 دقيقة)', 'Immediate (15 min)') : '${draft.scheduledDay} • ${draft.scheduledSlot}',
                    ),
                    if (draft.photos.isNotEmpty)
                      _RowItem(icon: Icons.photo_library_outlined, label: context.tr('المرفقات', 'Photos'), val: '${draft.photos.length}'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Price Range Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(context.tr('النطاق السعري التقديري', 'Estimated Price Range'), style: AppTypography.labelMd(c.textPrimary)),
                        const Spacer(),
                        Text('${cat.minPrice} - ${cat.maxPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 17, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        'ستتلقى عروض أسعار حقيقية ومباشرة من الفنيين القريبين فوراً، ولك حرية القبول أو التفاوض.',
                        'You will receive live upfront quotes from nearby pros and can accept or negotiate.',
                      ),
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Promo Code Card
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
                    Text(context.tr('كود الخصم أو الترويج', 'Promo Code'), style: AppTypography.labelMd(c.textPrimary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _promoCtrl,
                            decoration: InputDecoration(
                              hintText: 'TARIQAK20',
                              prefixIcon: Icon(Icons.confirmation_number_outlined, color: c.accentPurple),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(88, 52),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () => cubit.applyPromo(_promoCtrl.text),
                            child: Text(context.tr('تطبيق', 'Apply')),
                          ),
                        ),
                      ],
                    ),
                    if (draft.discountPercent > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr('تم تطبيق خصم ${draft.discountPercent}% بنجاح (${draft.promoCode})!', '${draft.discountPercent}% discount applied!'),
                        style: AppTypography.captionSm(c.successGreen).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ] else if (draft.promoError) ...[
                      const SizedBox(height: 8),
                      Text(
                        context.tr('كود غير صالح، جرب TARIQAK20 أو SHEROUK20', 'Invalid code. Try TARIQAK20 or SHEROUK20'),
                        style: AppTypography.captionSm(c.sosRed),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(context.tr('طريقة الدفع المفضلة للفني', 'Preferred Payment Method'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              ...PayMethod.values.map((m) {
                final active = draft.preferredPayment == m;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => cubit.setPaymentMethod(m),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: active ? c.electricBlue : c.border, width: active ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            PayBadge(m),
                            const Spacer(),
                            Icon(active ? Icons.check_circle : Icons.radio_button_unchecked, color: active ? c.electricBlue : c.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 18),
              TariqakPrimaryButton(
                label: context.tr('إرسال طلب الخدمة واستقبال العروض 🚀', 'Broadcast Request & Get Offers 🚀'),
                onPressed: _broadcast,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('لن يتم خصم أي مبالغ حتى اختيار الفني المناسب وتأكيد بدء الخدمة', 'No charges until you accept an offer'),
                textAlign: TextAlign.center,
                style: AppTypography.captionSm(c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  const _RowItem({required this.icon, required this.label, required this.val});
  final IconData icon;
  final String label;
  final String val;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.electricBlue),
          const SizedBox(width: 8),
          Text('$label: ', style: AppTypography.captionSm(c.textSecondary)),
          Expanded(child: Text(val, style: AppTypography.labelMd(c.textPrimary))),
        ],
      ),
    );
  }
}

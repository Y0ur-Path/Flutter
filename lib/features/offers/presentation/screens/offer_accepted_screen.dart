import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/quick_chat_sheet.dart';
import '../../../../core/widgets/status_stepper.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';

class OfferAcceptedScreen extends StatelessWidget {
  const OfferAcceptedScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = context.watch<OrdersCubit>().state.byId(orderId);
    if (order == null) {
      return Scaffold(body: Center(child: Text(context.tr('الطلب غير موجود', 'Order not found'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('تم تأكيد الحجز', 'Booking Confirmed'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.successTint,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.successGreen.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.check_circle, size: 54, color: c.successGreen),
                    const SizedBox(height: 10),
                    Text(context.tr('تم قبول العرض بنجاح!', 'Offer Accepted!'), style: AppTypography.headlineMd(c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        'الفني في طريقه إليك الآن لموقعك في ${order.addressAr} • وصول خلال ${order.etaMinutes} دقيقة',
                        'Technician is on the way to ${order.addressAr} • ${order.etaMinutes} min ETA',
                      ),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              StatusStepper(
                currentIndex: 1,
                steps: [
                  StepperNode(label: context.tr('تأكيد', 'Accepted'), icon: Icons.check),
                  StepperNode(label: context.tr('في الطريق', 'En Route'), icon: Icons.local_shipping),
                  StepperNode(label: context.tr('جاري العمل', 'Working'), icon: Icons.build),
                  StepperNode(label: context.tr('الدفع', 'Payment'), icon: Icons.verified),
                ],
              ),
              const SizedBox(height: 18),
              // Captain card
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
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: c.electricBlue.withValues(alpha: 0.14),
                          child: Icon(Icons.engineering, color: c.electricBlue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(child: Text(order.providerName, style: AppTypography.titleSm(c.textPrimary))),
                                  const SizedBox(width: 4),
                                  Icon(Icons.verified, size: 17, color: c.electricBlue),
                                ],
                              ),
                              Text('★ ${order.providerRating} (${order.providerReviewCount}) • ${order.techVehicleLabel}', style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    EgyptianPlate(letters: order.techPlateLetters, numbers: order.techPlateNumbers, scale: 0.9),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Launchers.call(context, order.providerPhone),
                            icon: const Icon(Icons.call, size: 18),
                            label: Text(context.tr('اتصال هاتفي', 'Call')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => showQuickChatSheet(
                              context,
                              partnerName: order.providerName,
                              partnerRole: order.providerRoleAr,
                            ),
                            icon: const Icon(Icons.chat_outlined, size: 18),
                            label: Text(context.tr('مراسلة فورية', 'Chat')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Price breakdown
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
                        Text(context.tr('تفاصيل الفاتورة والخدمة', 'Price Breakdown'), style: AppTypography.titleSm(c.textPrimary)),
                        const Spacer(),
                        Directionality(textDirection: TextDirection.ltr, child: Text(order.id, style: AppTypography.numeric(c.electricBlue, size: 13))),
                      ],
                    ),
                    const Divider(height: 18),
                    _PriceLine(order.serviceTitleAr, '${order.basePrice} ${context.tr('ج.م', 'EGP')}', c.textPrimary),
                    if (order.discountAmount > 0)
                      _PriceLine(context.tr('خصم الكوبون', 'Promo Discount'), '-${order.discountAmount} ${context.tr('ج.م', 'EGP')}', c.successGreen),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('السعر المتفق عليه نهائياً', 'Agreed Total'), style: AppTypography.labelMd(c.textPrimary)),
                        Text('${order.finalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 20, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, children: [PayBadge(order.paymentMethod)]),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakPrimaryButton(
                label: context.tr('تتبع مسار الفني على الخريطة الحية', 'Track Technician on Live Map'),
                icon: Icons.map,
                onPressed: () => context.go(AppRoutes.orderTrack(order.id)),
              ),
              const SizedBox(height: 10),
              TariqakSecondaryButton(
                label: context.tr('العودة للرئيسية', 'Back to Home'),
                onPressed: () => context.go(AppRoutes.customerHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine(this.title, this.val, this.color);
  final String title;
  final String val;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: AppTypography.bodyMd(c.textSecondary))),
          Text(val, style: AppTypography.numeric(color, size: 14)),
        ],
      ),
    );
  }
}

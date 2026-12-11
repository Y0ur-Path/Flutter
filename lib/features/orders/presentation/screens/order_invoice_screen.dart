import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/orders_cubit.dart';

class OrderInvoiceScreen extends StatelessWidget {
  const OrderInvoiceScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = context.watch<OrdersCubit>().state.byId(orderId);
    if (order == null) {
      return Scaffold(body: Center(child: Text(context.tr('الطلب غير موجود', 'Order not found'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('تفاصيل الطلب والفاتورة', 'Order & Invoice Details'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text(order.id, style: AppTypography.numeric(c.electricBlue, size: 17, w: FontWeight.w700))),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () => Launchers.copy(context, order.id),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                    child: Text(context.tr('مكتمل ومسدد', 'Completed & Paid'), style: AppTypography.captionSm(c.successGreen)),
                  ),
                ],
              ),
              Text('${order.dateLabel} • ${order.timeLabel}', style: AppTypography.captionSm(c.textSecondary)),
              const SizedBox(height: 14),
              if (order.milestones.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('مسار تنفيذ الخدمة', 'Service Execution Timeline'), style: AppTypography.titleSm(c.textPrimary)),
                      const SizedBox(height: 12),
                      ...order.milestones.map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle, size: 18, color: c.successGreen),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(child: Text(m.titleAr, style: AppTypography.labelMd(c.textPrimary))),
                                          Text(m.timeLabel, style: AppTypography.captionSm(c.textSecondary)),
                                        ],
                                      ),
                                      Text(m.subtitleAr, style: AppTypography.captionSm(c.textSecondary)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              // Technician + Vehicle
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
                              Text(order.providerName, style: AppTypography.titleSm(c.textPrimary)),
                              Text('${order.providerRoleAr} • ★ ${order.providerRating}', style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Launchers.call(context, order.providerPhone),
                          icon: Icon(Icons.call, color: c.electricBlue),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    Text('${context.tr('المركبة المخدومة:', 'Serviced Vehicle:')} ${order.vehicleName}', style: AppTypography.bodyMd(c.textPrimary)),
                    const SizedBox(height: 8),
                    EgyptianPlate(letters: order.vehiclePlateLetters, numbers: order.vehiclePlateNumbers, scale: 0.85),
                    const SizedBox(height: 12),
                    SheroukMap(
                      center: order.customerPos,
                      zoom: 14,
                      height: 140,
                      interactive: false,
                      showControls: false,
                      markers: [SheroukMap.pin(order.customerPos, Icons.pin_drop, c.electricBlue)],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Payment summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('تفاصيل الفاتورة والدفع', 'Payment Summary'), style: AppTypography.titleSm(c.textPrimary)),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(order.serviceTitleAr, style: AppTypography.bodyMd(c.textSecondary)),
                        Text('${order.basePrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 14)),
                      ],
                    ),
                    if (order.discountAmount > 0) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(context.tr('خصم الكوبون', 'Discount'), style: AppTypography.bodyMd(c.successGreen)),
                          Text('-${order.discountAmount} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.successGreen, size: 14)),
                        ],
                      ),
                    ],
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('الإجمالي المسدد', 'Total Paid'), style: AppTypography.titleSm(c.textPrimary)),
                        Text('${order.finalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 20, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    PayBadge(order.paymentMethod),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakPrimaryButton(
                label: context.tr('نسخ الفاتورة الضريبية الرسمية', 'Copy Official Invoice'),
                icon: Icons.copy,
                onPressed: () => Launchers.copy(
                  context,
                  '${order.invoiceId} | ${order.id} | ${order.serviceTitleAr} | ${order.finalPrice} EGP',
                  message: context.tr('تم نسخ الفاتورة بنجاح', 'Invoice copied'),
                ),
              ),
              if (order.rating == null) ...[
                const SizedBox(height: 10),
                TariqakSecondaryButton(
                  label: context.tr('تقييم الخدمة الآن', 'Rate Service'),
                  onPressed: () => context.push(AppRoutes.orderRate(order.id)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

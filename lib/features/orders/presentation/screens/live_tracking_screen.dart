import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/quick_chat_sheet.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/status_stepper.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../domain/order_entity.dart';
import '../cubit/orders_cubit.dart';

class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({super.key, required this.orderId});
  final String orderId;

  int _stepIdx(OrderStatus s) => switch (s) {
        OrderStatus.accepted => 0,
        OrderStatus.enRoute => 1,
        OrderStatus.inProgress => 2,
        OrderStatus.awaitingPayment || OrderStatus.completed => 3,
        _ => 1,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = context.watch<OrdersCubit>().state.byId(orderId);
    if (order == null) {
      return Scaffold(body: Center(child: Text(context.tr('الطلب غير موجود', 'Order not found'))));
    }
    final step = _stepIdx(order.status);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('تتبع الطلب المباشر', 'Live Order Tracking')),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_in_talk_outlined),
            onPressed: () => Launchers.call(context, order.providerPhone),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text(order.id, style: AppTypography.numeric(c.electricBlue, size: 15, w: FontWeight.w700))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      order.etaMinutes > 0
                          ? context.tr('الوصول المتوقع: ${order.etaMinutes} دقيقة', 'ETA: ${order.etaMinutes} min')
                          : context.tr('الفني في الموقع', 'Arrived on site'),
                      style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SheroukMap(
                center: order.techPos,
                zoom: 13.8,
                height: 230,
                polylines: [
                  Polyline(points: [order.techPos, order.customerPos], color: c.electricBlue, strokeWidth: 4),
                ],
                markers: [
                  SheroukMap.pin(order.customerPos, Icons.directions_car, c.sosRed, size: 36),
                  SheroukMap.pin(order.techPos, Icons.local_shipping, c.electricBlue, size: 36),
                ],
              ),
              const SizedBox(height: 16),
              StatusStepper(
                currentIndex: step,
                steps: [
                  StepperNode(label: context.tr('قبول الطلب', 'Accepted'), icon: Icons.check),
                  StepperNode(label: context.tr('في الطريق', 'En Route'), icon: Icons.route),
                  StepperNode(label: context.tr('بدء الصيانة', 'Working'), icon: Icons.build),
                  StepperNode(label: context.tr('إتمام الدفع', 'Payment'), icon: Icons.verified),
                ],
              ),
              const SizedBox(height: 16),
              // Captain Info Card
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
                            label: Text(context.tr('اتصال بالفني', 'Call')),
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
                            label: Text(context.tr('محادثة فورية', 'Chat')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Service Summary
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
                    Text(context.tr('تفاصيل حجز الخدمة', 'Service Details'), style: AppTypography.labelMd(c.textPrimary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: Text(order.serviceTitleAr, style: AppTypography.bodyMd(c.textSecondary))),
                        Text('${order.finalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 16, w: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${order.addressAr} • ${order.landmarkAr}', style: AppTypography.captionSm(c.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (order.status != OrderStatus.awaitingPayment && order.status != OrderStatus.completed)
                TariqakPrimaryButton(
                  label: context.tr('تحديث المرحلة (محاكاة وصول الفني)', 'Simulate Next Stage'),
                  icon: Icons.fast_forward,
                  onPressed: () => context.read<OrdersCubit>().advanceStage(order.id),
                ),
              if (order.status == OrderStatus.awaitingPayment || order.status == OrderStatus.inProgress) ...[
                const SizedBox(height: 10),
                TariqakPrimaryButton(
                  label: context.tr('المتابعة لإتمام الدفع', 'Proceed to Payment'),
                  icon: Icons.payments_outlined,
                  background: c.successGreen,
                  onPressed: () => context.push(AppRoutes.orderPayment(order.id)),
                ),
              ],
              if (order.status == OrderStatus.accepted || order.status == OrderStatus.enRoute) ...[
                const SizedBox(height: 10),
                TariqakSecondaryButton(
                  label: context.tr('إلغاء الطلب (مجاني قبل الوصول)', 'Cancel Order (Free)'),
                  color: c.sosRed,
                  onPressed: () {
                    context.read<OrdersCubit>().cancelOrder(order.id);
                    context.go(
                      AppPreviewConfig.showOnlyFirstTwelveScreens
                          ? AppRoutes.customerHome
                          : AppRoutes.customerOrders,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../vehicles/presentation/cubit/vehicles_cubit.dart';
import '../../domain/order_entity.dart';
import '../cubit/orders_cubit.dart';

class OrdersHistoryScreen extends StatefulWidget {
  const OrdersHistoryScreen({super.key});

  @override
  State<OrdersHistoryScreen> createState() => _OrdersHistoryScreenState();
}

class _OrdersHistoryScreenState extends State<OrdersHistoryScreen> {
  int _tab = 1; // 0: Active, 1: Completed, 2: Cancelled

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<OrdersCubit>().state;
    final lists = [state.activeOrders, state.completedOrders, state.cancelledOrders];
    final current = lists[_tab];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('سجل الطلبات والحالات', 'Orders History'))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  _TabPill(
                    label: context.tr('النشطة', 'Active'),
                    count: state.activeOrders.length,
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: context.tr('المكتملة', 'Completed'),
                    count: state.completedOrders.length,
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                  const SizedBox(width: 8),
                  _TabPill(
                    label: context.tr('الملغاة', 'Cancelled'),
                    count: state.cancelledOrders.length,
                    selected: _tab == 2,
                    onTap: () => setState(() => _tab = 2),
                  ),
                ],
              ),
            ),
            Expanded(
              child: current.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.car_crash_outlined, size: 64, color: c.electricBlue.withValues(alpha: 0.6)),
                          const SizedBox(height: 14),
                          Text(
                            _tab == 0
                                ? context.tr('لا توجد أي طلبات نشطة حالياً', 'No active requests right now')
                                : context.tr('لا توجد طلبات في هذا القسم', 'No orders in this tab'),
                            style: AppTypography.titleSm(c.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            context.tr('سيارتك بأمان والطريق سالك! هل تحتاج لمساعدة عاجلة أو حجز صيانة؟', 'Your car is safe! Need urgent assistance or scheduled care?'),
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyMd(c.textSecondary),
                          ),
                          const SizedBox(height: 18),
                          TariqakPrimaryButton(
                            label: context.tr('اطلب خدمة جديدة الآن', 'Request New Service'),
                            icon: Icons.add_circle_outline,
                            onPressed: () {
                              final v = context.read<VehiclesCubit>().state.defaultVehicle;
                              context.read<BookingWizardCubit>().startBooking(state.orders.first.category, vehicle: v);
                              context.push(AppRoutes.requestStep1);
                            },
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      itemCount: current.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _OrderCard(order: current[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({required this.label, required this.count, required this.selected, required this.onTap});
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Material(
        color: selected ? c.electricBlue : c.cardBg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: selected ? c.electricBlue : c.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: AppTypography.captionSm(selected ? Colors.white : c.textPrimary).copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Text('$count', style: AppTypography.numeric(selected ? Colors.white : c.electricBlue, size: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badgeColor = order.status == OrderStatus.completed
        ? c.successGreen
        : order.status == OrderStatus.cancelled
            ? c.sosRed
            : c.electricBlue;
    final badgeText = order.status == OrderStatus.completed
        ? context.tr('مكتمل', 'Completed')
        : order.status == OrderStatus.cancelled
            ? context.tr('ملغي', 'Cancelled')
            : context.tr('نشط الآن', 'Active');

    return Container(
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
              Directionality(textDirection: TextDirection.ltr, child: Text(order.id, style: AppTypography.numeric(c.electricBlue, size: 13))),
              const SizedBox(width: 8),
              Text('• ${order.dateLabel}', style: AppTypography.captionSm(c.textSecondary)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                child: Text(badgeText, style: AppTypography.captionSm(badgeColor).copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(order.serviceTitleAr, style: AppTypography.titleSm(c.textPrimary)),
          Text('${order.providerName} • ${order.addressAr}', style: AppTypography.captionSm(c.textSecondary)),
          const SizedBox(height: 10),
          Row(
            children: [
              PayBadge(order.paymentMethod),
              const Spacer(),
              Text('${order.finalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 17, w: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => order.isActive
                      ? context.push(AppRoutes.orderTrack(order.id))
                      : context.push(AppRoutes.orderInvoice(order.id)),
                  icon: Icon(order.isActive ? Icons.my_location : Icons.receipt_long, size: 17),
                  label: Text(order.isActive ? context.tr('تتبع مباشر', 'Live Track') : context.tr('تفاصيل الفاتورة', 'Invoice')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final v = context.read<VehiclesCubit>().state.defaultVehicle;
                    context.read<BookingWizardCubit>().startBooking(order.category, vehicle: v);
                    context.push(AppRoutes.requestStep1);
                  },
                  icon: const Icon(Icons.autorenew, size: 17),
                  label: Text(context.tr('إعادة الطلب', 'Reorder')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

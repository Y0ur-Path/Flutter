import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/orders_cubit.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.orderId});
  final String orderId;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PayMethod _method = PayMethod.cash;
  final _refCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  void _confirm(String orderId) {
    final ok = context.read<OrdersCubit>().completePayment(
          orderId,
          method: _method,
          reference: _refCtrl.text,
        );
    if (!ok) {
      setState(() => _error = context.tr(
          'يرجى إدخال رقم العملية المرجعي الصحيح (8 إلى 16 حرف/رقم)',
          'Enter a valid Reference Number (8-16 alphanumeric characters)'));
      return;
    }
    context.read<AuthCubit>().rewardLoyaltyPoints(30);
    if (AppPreviewConfig.showOnlyFirstTwelveScreens) {
      final order = context.read<OrdersCubit>().state.byId(orderId);
      final c = context.colors;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: c.cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: Icon(Icons.check_circle, size: 52, color: c.successGreen),
          title: Text(
            ctx.tr('تم تأكيد السداد بنجاح!', 'Payment Confirmed!'),
            style: AppTypography.headlineMd(c.textPrimary),
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (order != null)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '${order.invoiceId} • ${order.finalPrice} EGP',
                    style: AppTypography.numeric(c.electricBlue, size: 15, w: FontWeight.w700),
                  ),
                ),
              const SizedBox(height: 8),
              PayBadge(_method),
              const SizedBox(height: 8),
              Text(
                ctx.tr(
                  'شكراً لاستخدامك تطبيق طريقك! اكتمل عرض الشاشات (01 - 12).',
                  'Thank you for using Tariqak! Screens (01 - 12) flow completed.',
                ),
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd(c.textSecondary),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go(AppRoutes.customerHome);
              },
              style: FilledButton.styleFrom(backgroundColor: c.ctaBg, foregroundColor: c.ctaFg),
              child: Text(ctx.tr('العودة للرئيسية', 'Back to Home')),
            ),
          ],
        ),
      );
      return;
    }
    context.go(AppRoutes.orderRate(orderId));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = context.watch<OrdersCubit>().state.byId(widget.orderId);
    if (order == null) {
      return Scaffold(body: Center(child: Text(context.tr('الطلب غير موجود', 'Order not found'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('إتمام الخدمة والدفع', 'Service Completed & Payment'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.successTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.successGreen.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.verified, size: 44, color: c.successGreen),
                    const SizedBox(height: 8),
                    Text(context.tr('تم إنهاء الخدمة بنجاح!', 'Service Completed!'), style: AppTypography.headlineMd(c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('قام ${order.providerName} بإتمام الخدمة بدقة. جاهز للانطلاق بأمان.', '${order.providerName} completed your service safely.'),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Invoice Breakdown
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
                        Text(context.tr('تفاصيل الفاتورة', 'Invoice Breakdown'), style: AppTypography.titleSm(c.textPrimary)),
                        const Spacer(),
                        Directionality(textDirection: TextDirection.ltr, child: Text(order.invoiceId, style: AppTypography.numeric(c.electricBlue, size: 13))),
                      ],
                    ),
                    const Divider(height: 18),
                    _InvRow(order.serviceTitleAr, '${order.basePrice} ${context.tr('ج.م', 'EGP')}', c.textPrimary),
                    _InvRow(context.tr('مصاريف الانتقال والفحص السريع', 'Inspection & Travel'), context.tr('مشمول (0 ج.م)', 'Included'), c.successGreen),
                    if (order.discountAmount > 0)
                      _InvRow(context.tr('خصم كود الشروق (${order.promoCode ?? 'TARIQAK20'})', 'Promo Discount'), '-${order.discountAmount} ${context.tr('ج.م', 'EGP')}', c.successGreen),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.tr('الإجمالي النهائي المستحق', 'Total Due'), style: AppTypography.titleSm(c.textPrimary)),
                        Text('${order.finalPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 22, w: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('اختر وسيلة الدفع', 'Choose Payment Method'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              ...PayMethod.values.map((m) {
                final active = _method == m;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() {
                        _method = m;
                        _error = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: active ? c.electricBlue : c.border, width: active ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            PayBadge(m),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                m == PayMethod.cash
                                    ? context.tr('تسليم المبلغ نقداً للفني', 'Hand cash directly to technician')
                                    : context.tr('تحويل إلكتروني بلحظات', 'Instant electronic transfer'),
                                style: AppTypography.captionSm(c.textSecondary),
                              ),
                            ),
                            Icon(active ? Icons.check_circle : Icons.radio_button_unchecked, color: active ? c.electricBlue : c.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (_method.needsReference) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('رقم محفظة الفني المعتمدة', 'Verified Technician Wallet'), style: AppTypography.captionSm(c.textSecondary)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Directionality(textDirection: TextDirection.ltr, child: Text('01023456789', style: AppTypography.numeric(c.textPrimary, size: 17, w: FontWeight.w700))),
                          const Spacer(),
                          ActionChip(
                            avatar: const Icon(Icons.copy, size: 16),
                            label: Text(context.tr('نسخ', 'Copy')),
                            onPressed: () => Launchers.copy(
                              context,
                              '01023456789',
                              message: context.tr('تم نسخ رقم المحفظة', 'Wallet number copied'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: _refCtrl,
                          decoration: InputDecoration(
                            labelText: context.tr('رقم العملية المرجعي (Reference Number)', 'Reference Number'),
                            hintText: 'VF99412088',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: AppTypography.captionSm(c.sosRed)),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                child: Row(
                  children: [
                    Icon(Icons.security, color: c.electricBlue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('أنت محمي بالكامل: لا تدفع أي رسوم إضافية خارج قيمة هذه الفاتورة.', 'You are protected: never pay extra fees outside this invoice.'),
                        style: AppTypography.captionSm(c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakPrimaryButton(
                label: AppPreviewConfig.showOnlyFirstTwelveScreens
                    ? context.tr('تأكيد السداد وإنهاء العرض', 'Confirm Payment & Finish')
                    : context.tr('تأكيد السداد والمتابعة للتقييم', 'Confirm Payment & Rate'),
                icon: Icons.arrow_forward,
                onPressed: () => _confirm(order.id),
              ),
              const SizedBox(height: 10),
              TariqakSecondaryButton(
                label: context.tr('نسخ ملخص الفاتورة الرسمية', 'Copy Official Invoice Summary'),
                icon: Icons.receipt_long,
                onPressed: () => Launchers.copy(
                  context,
                  'Tariqak ${order.invoiceId} | ${order.serviceTitleAr} | ${order.finalPrice} EGP',
                  message: context.tr('تم نسخ ملخص الفاتورة', 'Invoice summary copied'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvRow extends StatelessWidget {
  const _InvRow(this.title, this.val, this.color);
  final String title;
  final String val;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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

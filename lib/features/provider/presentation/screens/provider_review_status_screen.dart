import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/provider_cubit.dart';

class ProviderReviewStatusScreen extends StatelessWidget {
  const ProviderReviewStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProviderCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('حالة مراجعة الحساب', 'Account Review Status'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.warningTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.warningAmber.withValues(alpha: 0.45)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.hourglass_top_rounded, size: 46, color: c.warningAmber),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('طلبك قيد المراجعة والتدقيق الفني!', 'Your Application is Under Technical Review!'),
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineMd(c.textPrimary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        'يقوم فريق توثيق منصة طريقك بمراجعة أوراق ورشتك (${state.businessName})، وسنتواصل معك خلال 3-6 ساعات.',
                        'Our verification team is reviewing ${state.businessName}. Typical response: 3-6 hours.',
                      ),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(context.tr('مراحل التدقيق والاعتماد', 'Verification Stages'), style: AppTypography.titleSm(c.textPrimary)),
                  const Spacer(),
                  Text(context.tr('2 من 4 مكتمل', '2 / 4 Done'), style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              _AuditTile(done: true, title: context.tr('تسجيل البيانات الأساسية', 'Basic Workshop Info'), sub: state.businessName, status: context.tr('مكتمل', 'Done')),
              _AuditTile(done: true, title: context.tr('رفع رخصة الورشة والوثائق', 'License & ID Documents'), sub: context.tr('تم استلام المستندات بوضوح عالي', 'Received clearly'), status: context.tr('مكتمل', 'Done')),
              _AuditTile(active: true, title: context.tr('فحص سجل السلامة والتسعير المعتمد', 'Safety & Pricing Audit'), sub: context.tr('المراجع الفني: ك. محمود الدسوقي', 'Reviewer: Eng. Mahmoud'), status: context.tr('جاري الفحص', 'Reviewing')),
              _AuditTile(title: context.tr('تفعيل استقبال الطلبات في الشروق', 'Enable Live Sherouk Requests'), sub: context.tr('يتاح تلقائياً عقب المكالمة الفنية', 'Auto-enabled after call'), status: context.tr('في الانتظار', 'Pending')),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('المستندات المرفقة للمراجعة', 'Attached Documents'), style: AppTypography.labelMd(c.textPrimary)),
                    const SizedBox(height: 8),
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.description_outlined, color: c.electricBlue),
                      title: const Text('رخصة ورشة الشروق.pdf'),
                      trailing: Icon(Icons.verified, size: 18, color: c.successGreen),
                    ),
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.badge_outlined, color: c.electricBlue),
                      title: const Text('بطاقة الرقم القومي.jpg'),
                      trailing: Icon(Icons.verified, size: 18, color: c.successGreen),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TariqakSecondaryButton(
                label: context.tr('تواصل مع منسق الشروق المباشر', 'Call Sherouk Coordinator'),
                icon: Icons.call,
                onPressed: () => Launchers.call(context, Sherouk.supportPhone),
              ),
              const SizedBox(height: 10),
              TariqakPrimaryButton(
                label: context.tr('تفعيل الحساب للدخول للوحة التحكم (معاينة)', 'Activate & Open Provider Dashboard (Demo)'),
                icon: Icons.dashboard_outlined,
                onPressed: () {
                  context.read<ProviderCubit>().approveAccountForDemo();
                  context.go(AppRoutes.providerDashboard);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuditTile extends StatelessWidget {
  const _AuditTile({
    this.done = false,
    this.active = false,
    required this.title,
    required this.sub,
    required this.status,
  });

  final bool done;
  final bool active;
  final String title;
  final String sub;
  final String status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = done ? c.successGreen : (active ? c.electricBlue : c.textSecondary);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
      child: Row(
        children: [
          Icon(done ? Icons.check_circle : (active ? Icons.sync : Icons.lock_outline), color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelMd(c.textPrimary)),
                Text(sub, style: AppTypography.captionSm(c.textSecondary)),
              ],
            ),
          ),
          Text(status, style: AppTypography.captionSm(color).copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../domain/auth_models.dart';
import '../cubit/auth_cubit.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final auth = context.watch<AuthCubit>().state;
    final isCustomer = auth.selectedRole == UserRole.customer;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: c.successTint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on, size: 15, color: c.successGreen),
                        const SizedBox(width: 4),
                        Text(
                          context.tr('الشروق، القاهرة • نشط الآن', 'El Sherouk, Cairo • Live'),
                          style: AppTypography.captionSm(c.successGreen).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: context.tr('الوضع الليلي', 'Dark Mode'),
                    onPressed: () => context.read<ThemeCubit>().toggle(),
                    icon: Icon(context.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                  ),
                  ActionChip(
                    label: Text(context.isAr ? 'EN' : 'عربي', style: AppTypography.captionSm(c.electricBlue)),
                    onPressed: () => context.read<LocaleCubit>().toggle(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(context.tr('مرحباً بك في طريقك', 'Welcome to Tariqak'), style: AppTypography.headlineXl(c.textPrimary)),
              const SizedBox(height: 6),
              Text(
                context.tr(
                  'اختر طريقة استخدامك للتطبيق لنخصص لك التجربة الأنسب على الطريق',
                  'Choose how you want to use the app for a tailored roadside experience',
                ),
                style: AppTypography.bodyMd(c.textSecondary),
              ),
              const SizedBox(height: 20),
              _RoleCard(
                selected: isCustomer,
                icon: Icons.directions_car_filled,
                accent: c.electricBlue,
                title: context.tr('أصحاب السيارات', 'Car Owners'),
                subtitle: context.tr('أحتاج خدمة لسيارتي', 'I need roadside or car service'),
                description: context.tr(
                  'ونش إنقاذ سريع، صيانة متنقلة، غسيل، تغيير إطارات، وحجز ورش معتمدة بأسعار تنافسية.',
                  'Fast hydraulic winch, mobile maintenance, wash, tires & verified Sherouk workshops.',
                ),
                pills: [
                  context.tr('عروض أسعار فورية', 'Instant Quotes'),
                  context.tr('تتبع حي للونش', 'Live Tracking'),
                  context.tr('كاش أو فودافون كاش', 'Cash / VF Cash'),
                ],
                onTap: () => context.read<AuthCubit>().selectRole(UserRole.customer),
              ),
              const SizedBox(height: 14),
              _RoleCard(
                selected: !isCustomer,
                icon: Icons.home_repair_service,
                accent: c.teal,
                title: context.tr('مقدمو الخدمة والورش', 'Service Providers & Workshops'),
                subtitle: context.tr('أنا مقدم خدمة أو صاحب ورشة', 'I am a technician or workshop owner'),
                description: context.tr(
                  'استقبل طلبات صيانة وإنقاذ فورية في مدينتك، أرسل عروضك وتفاوض مباشرة مع العملاء.',
                  'Receive instant breakdown requests in El Sherouk, send quotes and negotiate directly.',
                ),
                pills: [
                  context.tr('عمولة مخفضة', 'Low Fee'),
                  context.tr('تنبيهات فورية بالطلب', 'Live Alerts'),
                  context.tr('إدارة الفواتير', 'Invoices'),
                ],
                onTap: () => context.read<AuthCubit>().selectRole(UserRole.provider),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shield_outlined, color: c.electricBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('تغطية شاملة لطريق السويس والشروق', 'Full Suez Rd & El Sherouk Coverage'),
                            style: AppTypography.labelMd(c.textPrimary),
                          ),
                          Text(
                            context.tr('متوسط سرعة وصول ونش الإنقاذ حالياً 14 دقيقة', 'Average winch arrival currently 14 min'),
                            style: AppTypography.captionSm(c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('متابعة', 'Continue'),
                icon: Icons.arrow_forward,
                onPressed: () {
                  if (isCustomer) {
                    final target = AppPreviewConfig.showOnlyFirstSixScreens
                        ? AppRoutes.onboarding
                        : (auth.onboardingSeen ? AppRoutes.login : AppRoutes.onboarding);
                    context.go(target);
                  } else if (AppPreviewConfig.showOnlyFirstSixScreens) {
                    AppPreviewConfig.showNextStageMessage(context);
                  } else {
                    context.go(AppRoutes.providerRegister);
                  }
                },
              ),
              const SizedBox(height: 10),
              Text(
                context.tr(
                  'يمكنك تغيير نوع الحساب أو التبديل بينهما لاحقاً بكل سهولة من الإعدادات',
                  'You can switch between Customer and Provider modes anytime from Settings',
                ),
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

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.selected,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.pills,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final String description;
  final List<String> pills;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.cardBg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? accent : c.border, width: selected ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTypography.titleSm(c.textPrimary)),
                        Text(subtitle, style: AppTypography.captionSm(accent)),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: selected ? accent : c.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(description, style: AppTypography.bodyMd(c.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: pills
                    .map((p) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.surfaceElevated,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(p, style: AppTypography.captionSm(c.textPrimary)),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

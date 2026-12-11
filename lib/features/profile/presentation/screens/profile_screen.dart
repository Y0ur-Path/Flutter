import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/domain/auth_models.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../vehicles/presentation/cubit/vehicles_cubit.dart';
import '../widgets/saved_addresses_sheet.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final auth = context.watch<AuthCubit>().state;
    final user = auth.user;
    final vehicles = context.watch<VehiclesCubit>().state;
    final defaultCar = vehicles.defaultVehicle;
    final locale = context.watch<LocaleCubit>().state;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('الملف الشخصي والإعدادات', 'Profile & Settings'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if (user?.isGuest == true) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.accentPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.accentPurple.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.card_membership, color: c.accentPurple),
                        const SizedBox(width: 8),
                        Text(context.tr('حالة التصفح كزائر • خصم 20%', 'Guest Mode • 20% Welcome Off'), style: AppTypography.labelMd(c.accentPurple)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('سجّل حسابك لحفظ سياراتك، تتبع فواتيرك، والحصول على خصم ترحيبي في الشروق.', 'Create an account to save vehicles, invoices & get 20% off.'),
                      style: AppTypography.bodyMd(c.textPrimary),
                    ),
                    const SizedBox(height: 12),
                    TariqakPrimaryButton(
                      label: context.tr('إنشاء حساب الآن', 'Create Account Now'),
                      onPressed: () => context.go(AppRoutes.login),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            // User Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.border)),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: c.electricBlue.withValues(alpha: 0.14),
                        child: Icon(Icons.person, color: c.electricBlue, size: 30),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(child: Text(user?.name ?? 'أحمد عبد الرحمن', style: AppTypography.titleSm(c.textPrimary))),
                                const SizedBox(width: 4),
                                Icon(Icons.verified, size: 17, color: c.electricBlue),
                              ],
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                (user?.phone ?? '').isEmpty ? '+20 010 9876 5432' : user!.phone,
                                style: AppTypography.numeric(c.textSecondary, size: 13),
                              ),
                            ),
                            Text(context.tr('عضو مميز - الشروق', 'VIP Member - El Sherouk'), style: AppTypography.captionSm(c.electricBlue)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      _StatCol('${user?.completedOrders ?? 4}', context.tr('طلبات مكتملة', 'Completed')),
                      _StatCol('${vehicles.vehicles.length}', context.tr('سيارات مسجلة', 'Vehicles')),
                      _StatCol('${user?.loyaltyPoints ?? 120}', context.tr('نقطة ولاء', 'Loyalty Pts')),
                    ],
                  ),
                ],
              ),
            ),
            if (defaultCar != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('مركبتك الأساسية النشطة', 'Active Primary Vehicle'), style: AppTypography.captionSm(c.electricBlue)),
                          Text(defaultCar.displayName, style: AppTypography.titleSm(c.textPrimary)),
                          Text(defaultCar.color, style: AppTypography.captionSm(c.textSecondary)),
                        ],
                      ),
                    ),
                    EgyptianPlate(letters: defaultCar.plateLetters, numbers: defaultCar.plateNumbers, scale: 0.8),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Text(context.tr('الحساب والمركبات', 'Account & Vehicles'), style: AppTypography.labelMd(c.textSecondary)),
            const SizedBox(height: 8),
            _SettingTile(
              icon: Icons.garage_outlined,
              title: context.tr('سياراتي المسجلة', 'My Registered Vehicles'),
              sub: context.tr('${vehicles.vehicles.length} سيارات في الجراج', '${vehicles.vehicles.length} cars in garage'),
              onTap: () => context.push(AppRoutes.vehicles),
            ),
            _SettingTile(
              icon: Icons.bookmark_border,
              title: context.tr('العناوين المفضلة', 'Saved Addresses'),
              sub: context.tr('المنزل، العمل، حي الياقوت - الشروق', 'Home, Work, El Yaqout - Sherouk'),
              onTap: () => showSavedAddressesSheet(context),
            ),
            const SizedBox(height: 16),
            Text(context.tr('التفضيلات والدفع', 'Preferences & Payments'), style: AppTypography.labelMd(c.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('طرق الدفع المعتمدة', 'Supported Payments'), style: AppTypography.labelMd(c.textPrimary)),
                  const SizedBox(height: 8),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [PayBadge(PayMethod.vodafoneCash), PayBadge(PayMethod.instaPay), PayBadge(PayMethod.cash)],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Language Toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  Icon(Icons.translate, color: c.electricBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('لغة التطبيق', 'App Language'), style: AppTypography.labelMd(c.textPrimary)),
                        Text(context.tr('واجهة الاستخدام والتنبيهات', 'UI & alerts'), style: AppTypography.captionSm(c.textSecondary)),
                      ],
                    ),
                  ),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {locale.languageCode},
                    onSelectionChanged: (s) => context.read<LocaleCubit>().setLanguage(s.first),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Dark Mode Toggle
            SwitchListTile(
              value: isDark,
              onChanged: (v) => context.read<ThemeCubit>().setDark(v),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.border)),
              tileColor: c.cardBg,
              secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: c.electricBlue),
              title: Text(context.tr('الوضع الليلي (Dark Mode)', 'Dark Mode'), style: AppTypography.labelMd(c.textPrimary)),
              subtitle: Text(context.tr('مريح للعين أثناء القيادة ليلاً', 'Comfortable night-driving contrast'), style: AppTypography.captionSm(c.textSecondary)),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: auth.emergencyAlarmEnabled,
              onChanged: (v) => context.read<AuthCubit>().toggleEmergencyAlarm(v),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.border)),
              tileColor: c.cardBg,
              secondary: Icon(Icons.notifications_active_outlined, color: c.sosRed),
              title: Text(context.tr('تنبيهات الطوارئ الصوتية', 'Emergency Sound Alerts'), style: AppTypography.labelMd(c.textPrimary)),
              subtitle: Text(context.tr('صوت مرتفع لوصول الونش وفرق الإنقاذ', 'Loud ring when winch approaches'), style: AppTypography.captionSm(c.textSecondary)),
            ),
            const SizedBox(height: 16),
            Text(context.tr('الدعم والأمان والتبديل', 'Support & Role Switch'), style: AppTypography.labelMd(c.textSecondary)),
            const SizedBox(height: 8),
            _SettingTile(
              icon: Icons.swap_horiz,
              title: context.tr('التبديل إلى وضع مقدم الخدمة / الورشة', 'Switch to Provider / Workshop Mode'),
              sub: context.tr('استقبل الطلبات وقدّم عروض أسعار في الشروق', 'Receive requests & submit quotes'),
              onTap: () {
                context.read<AuthCubit>().switchRole(UserRole.provider);
                context.go(AppRoutes.providerDashboard);
              },
            ),
            _SettingTile(
              icon: Icons.support_agent,
              title: context.tr('فريق الدعم السريع 24/7', '24/7 Rapid Support'),
              sub: context.tr('متاح دائماً على مدار الساعة (${Sherouk.supportPhone})', 'Always online (${Sherouk.supportPhone})'),
              onTap: () => Launchers.call(context, Sherouk.supportPhone),
            ),
            const SizedBox(height: 14),
            TariqakSecondaryButton(
              label: context.tr('تسجيل الخروج', 'Log Out'),
              icon: Icons.logout,
              color: c.sosRed,
              onPressed: () async {
                await context.read<AuthCubit>().logout();
                if (context.mounted) context.go(AppRoutes.roleSelection);
              },
            ),
            const SizedBox(height: 12),
            Text(
              context.tr('إصدار التطبيق v1.0.0 • خدمة معتمدة لمدينة الشروق وضواحي شرق القاهرة', 'v1.0.0 • Certified for El Sherouk & East Cairo'),
              textAlign: TextAlign.center,
              style: AppTypography.captionSm(c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTypography.numeric(c.electricBlue, size: 18, w: FontWeight.w700)),
          Text(label, style: AppTypography.captionSm(c.textSecondary)),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.sub, required this.onTap});
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
      child: ListTile(
        leading: Icon(icon, color: c.electricBlue),
        title: Text(title, style: AppTypography.labelMd(c.textPrimary)),
        subtitle: Text(sub, style: AppTypography.captionSm(c.textSecondary)),
        trailing: Icon(Icons.chevron_right, color: c.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

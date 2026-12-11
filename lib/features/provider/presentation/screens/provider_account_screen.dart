import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/domain/auth_models.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/provider_cubit.dart';

class ProviderAccountScreen extends StatelessWidget {
  const ProviderAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProviderCubit>().state;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final lang = context.watch<LocaleCubit>().state.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('حساب الورشة والإعدادات', 'Workshop Account'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: c.teal.withValues(alpha: 0.14),
                    child: Icon(Icons.storefront, color: c.teal, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(child: Text(state.businessName, style: AppTypography.titleSm(c.textPrimary))),
                            const SizedBox(width: 4),
                            Icon(Icons.verified, size: 17, color: c.electricBlue),
                          ],
                        ),
                        Text(state.address, style: AppTypography.captionSm(c.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              tileColor: c.cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.border)),
              leading: Icon(Icons.verified_user_outlined, color: c.electricBlue),
              title: Text(context.tr('حالة توثيق الورشة', 'Verification Status'), style: AppTypography.labelMd(c.textPrimary)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.providerReviewStatus),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: isDark,
              onChanged: (v) => context.read<ThemeCubit>().setDark(v),
              tileColor: c.cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: c.border)),
              secondary: Icon(Icons.dark_mode_outlined, color: c.electricBlue),
              title: Text(context.tr('الوضع الليلي', 'Dark Mode'), style: AppTypography.labelMd(c.textPrimary)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Row(
                children: [
                  Icon(Icons.translate, color: c.electricBlue),
                  const SizedBox(width: 12),
                  Expanded(child: Text(context.tr('اللغة', 'Language'), style: AppTypography.labelMd(c.textPrimary))),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {lang},
                    onSelectionChanged: (s) => context.read<LocaleCubit>().setLanguage(s.first),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TariqakPrimaryButton(
              label: context.tr('التبديل إلى حساب العميل', 'Switch to Customer Mode'),
              icon: Icons.swap_horiz,
              onPressed: () {
                context.read<AuthCubit>().switchRole(UserRole.customer);
                context.go(AppRoutes.customerHome);
              },
            ),
            const SizedBox(height: 10),
            TariqakSecondaryButton(
              label: context.tr('تسجيل الخروج', 'Log Out'),
              color: c.sosRed,
              onPressed: () async {
                await context.read<AuthCubit>().logout();
                if (context.mounted) context.go(AppRoutes.roleSelection);
              },
            ),
          ],
        ),
      ),
    );
  }
}

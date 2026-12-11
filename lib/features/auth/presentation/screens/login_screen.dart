import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/payment_badge.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../domain/auth_models.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController(text: '1098765432');

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final ok = await context.read<AuthCubit>().sendOtp(_phoneCtrl.text);
    if (ok && mounted) context.push(AppRoutes.otp);
  }

  Future<void> _google() async {
    await context.read<AuthCubit>().signInWithGoogle();
    if (!mounted) return;
    final role = context.read<AuthCubit>().state.selectedRole;
    context.go(role == UserRole.provider ? AppRoutes.providerDashboard : AppRoutes.customerHome);
  }

  Future<void> _guest() async {
    await context.read<AuthCubit>().enterAsGuest();
    if (mounted) context.go(AppRoutes.customerHome);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<AuthCubit>().state;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.roleSelection)),
        title: Text(context.tr('تسجيل الدخول', 'Sign In')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: c.electricBlue, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.electric_bolt, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('طريقك • الشروق', 'Tariqak • El Sherouk'), style: AppTypography.titleSm(c.textPrimary)),
                          Text(
                            context.tr('خدمات سيارات فورية بالشروق والطرق السريعة', 'Instant car rescue in Sherouk & highways'),
                            style: AppTypography.captionSm(c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(context.tr('أهلاً بعودتك!', 'Welcome Back!'), style: AppTypography.headlineLg(c.textPrimary)),
              const SizedBox(height: 4),
              Text(
                context.tr(
                  'سجل دخولك لمتابعة خدماتك وسياراتك المسجلة',
                  'Sign in to manage your vehicles, requests & invoices',
                ),
                style: AppTypography.bodyMd(c.textSecondary),
              ),
              const SizedBox(height: 18),
              TariqakSecondaryButton(
                label: context.tr('متابعة باستخدام Google', 'Continue with Google'),
                icon: Icons.g_mobiledata_rounded,
                height: 52,
                color: c.textPrimary,
                onPressed: state.loading ? null : _google,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(context.tr('أو عبر رقم الهاتف المصري', 'Or via Egyptian Mobile'), style: AppTypography.captionSm(c.textSecondary)),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 18),
              Text(context.tr('رقم الهاتف المحمول', 'Mobile Number'), style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: AppTypography.numeric(c.textPrimary, size: 16),
                  decoration: InputDecoration(
                    hintText: '10 9876 5432',
                    prefixIcon: Container(
                      width: 82,
                      alignment: Alignment.center,
                      child: Text('🇪🇬 +20', style: AppTypography.numeric(c.textPrimary, size: 14)),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => _phoneCtrl.clear(),
                    ),
                  ),
                ),
              ),
              if (state.errorKey == 'invalid_phone') ...[
                const SizedBox(height: 8),
                Text(
                  context.tr('أدخل رقم هاتف مصري صحيح (010 / 011 / 012 / 015)', 'Enter a valid Egyptian mobile (010/011/012/015)'),
                  style: AppTypography.captionSm(c.sosRed),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.mark_chat_unread_outlined, size: 16, color: c.electricBlue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.tr('سنرسل لك رمز تأكيد (OTP) مكون من 6 أرقام عبر واتساب أو رسالة نصية', 'We will send a 6-digit OTP via WhatsApp or SMS'),
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('تأكيد وتسجيل الدخول', 'Send Verification Code'),
                icon: Icons.arrow_forward,
                loading: state.loading,
                onPressed: _sendOtp,
              ),
              const SizedBox(height: 12),
              TariqakSecondaryButton(
                label: context.tr('الدخول كزائر وتصفح الخدمات أولاً', 'Continue as Guest'),
                icon: Icons.explore_outlined,
                height: 50,
                onPressed: _guest,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _TrustChip(
                      icon: Icons.near_me,
                      title: context.tr('تغطية الشروق والمحاور', 'Sherouk Coverage'),
                      sub: context.tr('وصول خلال 15 دقيقة', '15 min ETA'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TrustChip(
                      icon: Icons.verified_user_outlined,
                      title: context.tr('أسعار محددة وضمان', 'Upfront Prices'),
                      sub: context.tr('بدون فصال أو مفاجآت', 'No surprises'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('طرق دفع معتمدة ومريحة على الطريق:', 'Accepted roadside payments:'),
                textAlign: TextAlign.center,
                style: AppTypography.captionSm(c.textSecondary),
              ),
              const SizedBox(height: 8),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  PayBadge(PayMethod.cash),
                  PayBadge(PayMethod.vodafoneCash),
                  PayBadge(PayMethod.instaPay),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustChip extends StatelessWidget {
  const _TrustChip({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: c.electricBlue, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.captionSm(c.textPrimary).copyWith(fontWeight: FontWeight.w700)),
                Text(sub, style: AppTypography.captionSm(c.textSecondary).copyWith(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

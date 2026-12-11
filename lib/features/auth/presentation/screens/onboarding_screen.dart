import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/auth_cubit.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AuthCubit>().completeOnboarding();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final slides = [
      (
        Icons.minor_crash,
        c.electricBlue,
        context.tr('اطلب خدمات سيارتك أينما كنت', 'Request Car Services Anywhere'),
        context.tr(
          'غسيل، كاوتش، ونش، بنزين أو صيانة عند بيتك أو على الطريق السريع بأعلى جاهزية وسرعة.',
          'Car wash, tire repair, hydraulic winch, fuel or mobile maintenance right at your spot.',
        ),
        context.tr('وصول خلال 15 دقيقة', '15 Min Arrival'),
      ),
      (
        Icons.handshake_outlined,
        c.teal,
        context.tr('قارن العروض وتفاوض بحرية', 'Compare Offers & Negotiate'),
        context.tr(
          'استقبل أسعاراً فورية من الورش ومقدمي الخدمة بدون وسطاء أو عمولات مبالغ فيها وبوضوح تام.',
          'Receive live upfront offers from verified Sherouk workshops and negotiate freely.',
        ),
        context.tr('أسعار معلنة ومضمونة', 'Transparent Pricing'),
      ),
      (
        Icons.map_outlined,
        c.accentPurple,
        context.tr('تتبع حي ومباشر على الخريطة', 'Live Map Tracking'),
        context.tr(
          'شاهد ونش الإنقاذ أو الفني وهو في طريقه إليك لحظة بلحظة مع وقت وصول دقيق واحترافي.',
          'Watch your winch or technician move toward you in real time with accurate ETA.',
        ),
        context.tr('تغطية الشروق وطريق السويس', 'Sherouk & Suez Rd'),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Row(
                    children: [
                      Icon(Icons.directions_car, color: c.electricBlue),
                      const SizedBox(width: 6),
                      Text(context.tr('طريقك', 'Tariqak'), style: AppTypography.titleSm(c.textPrimary)),
                    ],
                  ),
                  const Spacer(),
                  TariqakGhostButton(label: context.tr('تخطي', 'Skip'), onPressed: _finish),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) {
                    final s = slides[i];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            color: s.$2.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: s.$2.withValues(alpha: 0.25), width: 2),
                          ),
                          child: Icon(s.$1, size: 78, color: s.$2),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(999)),
                          child: Text(s.$5, style: AppTypography.captionSm(s.$2).copyWith(fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 18),
                        Text(s.$3, textAlign: TextAlign.center, style: AppTypography.headlineLg(c.textPrimary)),
                        const SizedBox(height: 10),
                        Text(s.$4, textAlign: TextAlign.center, style: AppTypography.bodyLg(c.textSecondary)),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? c.electricBlue : c.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: _index == slides.length - 1 ? context.tr('ابدأ الآن', 'Get Started') : context.tr('التالي', 'Next'),
                icon: Icons.arrow_forward,
                onPressed: () {
                  if (_index < slides.length - 1) {
                    _pageCtrl.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
                  } else {
                    _finish();
                  }
                },
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.tr('لديك حساب بالفعل؟ ', 'Already have an account? '), style: AppTypography.bodyMd(c.textSecondary)),
                  TariqakGhostButton(label: context.tr('تسجيل الدخول', 'Log In'), onPressed: _finish),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

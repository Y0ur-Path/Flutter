import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoNavigate = true});

  final bool autoNavigate;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.autoNavigate) {
      _timer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) context.go(AppRoutes.roleSelection);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  context.tr('خدمة فورية ٢٤/٧ في الشروق ومصر', '24/7 Instant Rescue in El Sherouk & Egypt'),
                  style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const Spacer(),
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.navy, c.electricBlue],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: c.electricBlue.withValues(alpha: 0.25),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(Icons.directions_car_filled, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 20),
              Text(context.tr('طريقك', 'Tariqak'), style: AppTypography.headlineXl(c.textPrimary).copyWith(fontSize: 34)),
              Text(
                'YOUR PATH',
                style: AppTypography.numeric(c.electricBlue, size: 13, w: FontWeight.w700)
                    .copyWith(letterSpacing: 3.2),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('رفيقك الموثوق على الطريق في مصر', 'Your Trusted Roadside Companion in Egypt'),
                textAlign: TextAlign.center,
                style: AppTypography.bodyLg(c.textSecondary),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _CapBadge(icon: Icons.emergency_share, title: context.tr('إنقاذ سريع', 'Fast Rescue'), sub: context.tr('١٥ دقيقة', '15 min'), color: c.sosRed),
                  _CapBadge(icon: Icons.verified, title: context.tr('ورش معتمدة', 'Verified'), sub: context.tr('فحص دقيق', 'Inspected'), color: c.electricBlue),
                  _CapBadge(icon: Icons.local_car_wash, title: context.tr('غسيل متنقل', 'Mobile Wash'), sub: context.tr('عند باب بيتك', 'At your door'), color: c.teal),
                ],
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _ctrl.value,
                    minHeight: 6,
                    backgroundColor: c.border,
                    color: c.electricBlue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('جاري تهيئة خدمات المساعدة والموقع...', 'Initializing assistance & location...'),
                style: AppTypography.captionSm(c.textSecondary),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => context.go(AppRoutes.roleSelection),
                child: Text(
                  context.tr('v1.0.0 • صُنع بكل فخر في مصر 🇪🇬', 'v1.0.0 • Proudly Built in Egypt 🇪🇬'),
                  style: AppTypography.captionSm(c.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapBadge extends StatelessWidget {
  const _CapBadge({required this.icon, required this.title, required this.sub, required this.color});
  final IconData icon;
  final String title;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.labelMd(c.textPrimary).copyWith(fontSize: 12)),
              Text(sub, style: AppTypography.captionSm(c.textSecondary).copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/sos_cubit.dart';

class SosStep2VerifyScreen extends StatefulWidget {
  const SosStep2VerifyScreen({super.key});

  @override
  State<SosStep2VerifyScreen> createState() => _SosStep2VerifyScreenState();
}

class _SosStep2VerifyScreenState extends State<SosStep2VerifyScreen> {
  final _phoneCtrl = TextEditingController(text: '1098765432');
  final _codeCtrl = TextEditingController(text: '1234');
  final _plateCtrl = TextEditingController();
  final _carCtrl = TextEditingController();

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    _plateCtrl.dispose();
    _carCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<SosCubit>().state;
    final authUser = context.watch<AuthCubit>().state.user;
    final loggedIn = authUser != null && !authUser.isGuest;
    final isFuel = state.breakdown == SosBreakdown.fuel;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('التحقق والتأكيد الفوري • خطوة 2', 'Quick SOS Verify • Step 2'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_user, color: c.electricBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr(
                          'توجيه أقرب فريق إنقاذ بدقة متناهية وتفادي البلاغات الوهمية بدون تسجيل مسبق.',
                          'Pinpoint dispatch without full registration.',
                        ),
                        style: AppTypography.captionSm(c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SheroukMap(
                center: state.location,
                zoom: 14.4,
                height: 185,
                onTap: (p) => context.read<SosCubit>().updateLocation(p, label: context.tr('نقطة طوارئ محددة على الخريطة', 'Pinned SOS location')),
                markers: [SheroukMap.pin(state.location, Icons.emergency_share, c.sosRed, size: 40)],
              ),
              const SizedBox(height: 12),
              Text('${state.locationLabel} • ${context.tr('مخدوم بـ 4 دوريات نشطة', '4 active units nearby')}', style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 14),
              if (!loggedIn) ...[
                Text(context.tr('رقم هاتف الاتصال للطوارئ (تأكيد لمرة واحدة)', 'Emergency Contact Number (One-Time Verify)'), style: AppTypography.labelMd(c.textPrimary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(prefixText: '+20 ', hintText: '10 9876 5432'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(minimumSize: const Size(110, 52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => context.read<SosCubit>().sendQuickOtp(_phoneCtrl.text),
                        child: Text(context.tr('إرسال الرمز', 'Send')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: InputDecoration(
                      labelText: context.tr('كود التحقق السريع (4 أرقام - جرب 1234)', '4-Digit Quick Code (try 1234)'),
                    ),
                  ),
                ),
              ],
              if (state.errorKey != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    context.tr('تحقق من رقم الهاتف أو رمز التأكيد المكون من 4 أرقام', 'Check phone number or 4-digit code'),
                    style: AppTypography.captionSm(c.sosRed),
                  ),
                ),
              const SizedBox(height: 6),
              Text(context.tr('بيانات السيارة للتعرف السريع (اختياري)', 'Vehicle Details (Optional)'), style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _plateCtrl,
                      decoration: InputDecoration(hintText: context.tr('رقم اللوحة', 'Plate')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _carCtrl,
                      decoration: InputDecoration(hintText: context.tr('لون ونوع المركبة', 'Car & Color')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isFuel ? c.warningTint : c.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isFuel ? c.warningAmber : c.border),
                ),
                child: Row(
                  children: [
                    Icon(isFuel ? Icons.local_gas_station : Icons.airport_shuttle, color: isFuel ? c.warningAmber : c.sosRed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isFuel
                            ? context.tr(
                                'دورية بنزين طوارئ متاحة (بنزين ${state.fuelOctane} • ${state.fuelLiters} لتر بجالون أمان • وصول 11 دقيقة)',
                                'Emergency fuel unit ready (Octane ${state.fuelOctane} • ${state.fuelLiters}L • 11 min ETA)',
                              )
                            : context.tr(
                                'ونش الهيدروليك الأقرب متاح (يبعد 4.2 كم • وصول 11 دقيقة)',
                                'Nearest Hydraulic Winch Ready (4.2 km • 11 min ETA)',
                              ),
                        style: AppTypography.labelMd(c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakSosButton(
                label: isFuel
                    ? context.tr('تأكيد واستدعاء بنزين الطوارئ الآن', 'Dispatch Emergency Fuel Now')
                    : context.tr('تأكيد واستدعاء أقرب ونش الآن (فوري)', 'Dispatch Nearest Winch Now'),
                pulse: true,
                icon: Icons.crisis_alert,
                onPressed: () {
                  final ok = context.read<SosCubit>().dispatchNow(
                        code: _codeCtrl.text,
                        plate: _plateCtrl.text,
                        vehicle: _carCtrl.text,
                        skipOtp: loggedIn,
                      );
                  if (ok) context.go(AppRoutes.sosActive);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

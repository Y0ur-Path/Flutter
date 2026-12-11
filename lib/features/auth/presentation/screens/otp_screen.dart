import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../domain/auth_models.dart';
import '../cubit/auth_cubit.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _code = '';
  int _seconds = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pressDigit(String d) {
    if (_code.length >= 6) return;
    setState(() => _code += d);
  }

  void _backspace() {
    if (_code.isEmpty) return;
    setState(() => _code = _code.substring(0, _code.length - 1));
  }

  Future<void> _submit() async {
    final ok = await context.read<AuthCubit>().verifyOtp(_code);
    if (!ok || !mounted) return;
    final role = context.read<AuthCubit>().state.selectedRole;
    context.go(role == UserRole.provider ? AppRoutes.providerDashboard : AppRoutes.customerHome);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<AuthCubit>().state;
    final masked = state.pendingPhone.isEmpty ? '10****5432' : state.pendingPhone;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('التحقق من رقم الهاتف', 'Phone Verification'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.tr('رمز التأكيد السريع', 'Quick Verification Code'), style: AppTypography.headlineMd(c.textPrimary)),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        'أدخل رمز التحقق المكون من 6 أرقام المرسل عبر رسالة نصية وواتساب إلى:',
                        'Enter the 6-digit code sent via SMS & WhatsApp to:',
                      ),
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text('🇪🇬 +20 0$masked', style: AppTypography.numeric(c.textPrimary, size: 15)),
                        ),
                        const SizedBox(width: 8),
                        TariqakGhostButton(
                          label: context.tr('تعديل الرقم', 'Edit'),
                          onPressed: () => context.pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(6, (i) {
                          final filled = i < _code.length;
                          final active = i == _code.length;
                          return Container(
                            width: 48,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.cardBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: active ? c.electricBlue : (filled ? c.textPrimary : c.border),
                                width: active ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              filled ? _code[i] : '•',
                              style: AppTypography.numeric(
                                filled ? c.textPrimary : c.textSecondary,
                                size: 20,
                                w: FontWeight.w700,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TariqakGhostButton(
                        label: context.tr('تعبئة الرمز التجريبي (123456)', 'Auto-fill demo code (123456)'),
                        onPressed: () => setState(() => _code = '123456'),
                      ),
                    ),
                    if (state.errorKey == 'invalid_otp')
                      Center(
                        child: Text(
                          context.tr('الرمز غير صحيح، أدخل 6 أرقام', 'Invalid code, enter 6 digits'),
                          style: AppTypography.captionSm(c.sosRed),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(context.tr('إعادة إرسال الرمز خلال', 'Resend code in'), style: AppTypography.captionSm(c.textSecondary)),
                              _seconds > 0
                                  ? Text('00:${_seconds.toString().padLeft(2, '0')}', style: AppTypography.numeric(c.electricBlue, size: 14))
                                  : TariqakGhostButton(label: context.tr('إعادة الإرسال الآن', 'Resend now'), onPressed: _startTimer),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: _startTimer,
                                  icon: Icon(Icons.chat_outlined, size: 18, color: c.successGreen),
                                  label: Text(context.tr('عبر WhatsApp', 'WhatsApp'), style: AppTypography.captionSm(c.textPrimary)),
                                ),
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: _startTimer,
                                  icon: Icon(Icons.call_outlined, size: 18, color: c.electricBlue),
                                  label: Text(context.tr('إعادة الاتصال بي', 'Call Me'), style: AppTypography.captionSm(c.textPrimary)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Custom numeric keypad
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: BoxDecoration(
                color: c.cardBg,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: Column(
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        for (final row in [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                        ])
                          Row(
                            children: row
                                .map((d) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(10),
                                          onTap: () => _pressDigit(d),
                                          child: Container(
                                            height: 44,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: c.scaffoldBg,
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(d, style: AppTypography.numeric(c.textPrimary, size: 18)),
                                          ),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        Row(
                          children: [
                            const Expanded(child: SizedBox(height: 44)),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => _pressDigit('0'),
                                  child: Container(
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: c.scaffoldBg, borderRadius: BorderRadius.circular(10)),
                                    child: Text('0', style: AppTypography.numeric(c.textPrimary, size: 18)),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: IconButton(
                                onPressed: _backspace,
                                icon: Icon(Icons.backspace_outlined, color: c.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TariqakPrimaryButton(
                    label: context.tr('تأكيد ومتابعة', 'Verify & Continue'),
                    icon: Icons.lock_outline,
                    loading: state.loading,
                    onPressed: _code.length == 6 ? _submit : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

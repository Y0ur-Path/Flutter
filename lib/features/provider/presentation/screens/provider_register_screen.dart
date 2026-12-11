import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/sherouk.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/provider_cubit.dart';

class ProviderRegisterScreen extends StatefulWidget {
  const ProviderRegisterScreen({super.key});

  @override
  State<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends State<ProviderRegisterScreen> {
  late final _nameCtrl = TextEditingController(text: context.read<ProviderCubit>().state.businessName);
  late final _phoneCtrl = TextEditingController(text: context.read<ProviderCubit>().state.phone);
  late final _addrCtrl = TextEditingController(text: context.read<ProviderCubit>().state.address);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<ProviderCubit>().state;
    final cubit = context.read<ProviderCubit>();

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(AppRoutes.roleSelection)),
        title: Text(context.tr('تسجيل مزود خدمة جديد', 'Provider Registration')),
      ),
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
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.stars, color: c.electricBlue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('أهلاً بك في شبكة مدينة الشروق المعتمدة!', 'Welcome to El Sherouk Verified Network!'),
                            style: AppTypography.titleSm(c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('نضمن لك طلبات إغاثة مباشرة على مدار 24 ساعة وعمولة 0% خلال أول 30 يوماً.', '24/7 direct rescue requests & 0% commission for the first 30 days.'),
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('بيانات المركز أو الفني', 'Workshop / Technician Details'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(labelText: context.tr('اسم المركز / الورشة أو الاسم التجاري', 'Workshop / Business Name')),
              ),
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.tr('رقم الهاتف للتواصل والواتساب', 'WhatsApp & Call Phone'),
                    prefixText: '+20 ',
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _addrCtrl,
                decoration: InputDecoration(
                  labelText: context.tr('العنوان الدقيق أو أقرب علامة مميزة بالشروق', 'Address / Landmark in Sherouk'),
                  prefixIcon: Icon(Icons.location_on, color: c.electricBlue),
                ),
              ),
              const SizedBox(height: 18),
              Text(context.tr('الخدمات وقائمة الأسعار المبدئية', 'Services & Base Pricing'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              ...state.services.map((s) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                    child: Row(
                      children: [
                        Switch(value: s.enabled, onChanged: (v) => cubit.toggleService(s.id, v)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.titleAr, style: AppTypography.labelMd(c.textPrimary)),
                              Text(s.subtitleAr, style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                        Text('${s.price} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 15)),
                      ],
                    ),
                  )),
              if (state.emergencyFuelEnabled) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.warningTint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.warningAmber.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_gas_station, color: c.warningAmber, size: 20),
                          const SizedBox(width: 8),
                          Text(context.tr('إعدادات خدمة بنزين الطوارئ', 'Emergency Fuel Settings'), style: AppTypography.labelMd(c.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: Text(context.tr('بنزين 92', 'Octane 92')),
                            selected: state.supportsOctane92,
                            onSelected: (v) => cubit.setFuelCapabilities(octane92: v),
                          ),
                          FilterChip(
                            label: Text(context.tr('بنزين 95', 'Octane 95')),
                            selected: state.supportsOctane95,
                            onSelected: (v) => cubit.setFuelCapabilities(octane95: v),
                          ),
                          for (final l in [10, 20, 30])
                            ChoiceChip(
                              label: Text(context.tr('حتى $l لتر', 'Up to ${l}L')),
                              selected: state.maxFuelLiters == l,
                              onSelected: (_) => cubit.setFuelCapabilities(maxLiters: l),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(context.tr('نصف قطر التغطية الميدانية', 'Coverage Radius'), style: AppTypography.titleSm(c.textPrimary)),
                  const Spacer(),
                  Text('${state.coverageRadiusKm.round()} ${context.tr('كم', 'km')}', style: AppTypography.numeric(c.electricBlue, size: 17, w: FontWeight.w700)),
                ],
              ),
              Slider(
                min: 1,
                max: 25,
                divisions: 24,
                value: state.coverageRadiusKm,
                activeColor: c.electricBlue,
                onChanged: cubit.setRadius,
              ),
              SheroukMap(
                center: Sherouk.center,
                zoom: 12.2,
                height: 170,
                interactive: false,
                showControls: false,
                circles: [
                  CircleMarker(
                    point: Sherouk.center,
                    radius: state.coverageRadiusKm * 220,
                    useRadiusInMeter: true,
                    color: c.electricBlue.withValues(alpha: 0.14),
                    borderColor: c.electricBlue,
                    borderStrokeWidth: 2,
                  ),
                ],
                markers: [SheroukMap.pin(Sherouk.center, Icons.storefront, c.electricBlue)],
              ),
              const SizedBox(height: 16),
              Text(context.tr('الوثائق وصورة الورشة', 'Documents & Workshop Photo'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: cubit.toggleUploadLogo,
                      icon: Icon(state.uploadedLogo ? Icons.check_circle : Icons.add_photo_alternate, color: state.uploadedLogo ? c.successGreen : c.electricBlue),
                      label: Text(context.tr('واجهة الورشة', 'Workshop Photo')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: cubit.toggleUploadDoc,
                      icon: Icon(state.uploadedCommercialReg ? Icons.check_circle : Icons.upload_file, color: state.uploadedCommercialReg ? c.successGreen : c.electricBlue),
                      label: Text(context.tr('السجل التجاري', 'Commercial Reg')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('متابعة واستكمال البيانات', 'Submit for Review'),
                icon: Icons.arrow_forward,
                onPressed: () {
                  cubit.updateRegistration(
                    name: _nameCtrl.text.trim(),
                    phone: _phoneCtrl.text.trim(),
                    address: _addrCtrl.text.trim(),
                  );
                  context.go(AppRoutes.providerReviewStatus);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

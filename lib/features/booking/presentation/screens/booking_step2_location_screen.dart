import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/constants/sherouk.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/booking_wizard_cubit.dart';

class BookingStep2LocationScreen extends StatefulWidget {
  const BookingStep2LocationScreen({super.key});

  @override
  State<BookingStep2LocationScreen> createState() => _BookingStep2LocationScreenState();
}

class _BookingStep2LocationScreenState extends State<BookingStep2LocationScreen> {
  late final TextEditingController _landmarkCtrl =
      TextEditingController(text: context.read<BookingWizardCubit>().state.landmarkNote);

  @override
  void dispose() {
    _landmarkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final draft = context.watch<BookingWizardCubit>().state;
    final cubit = context.read<BookingWizardCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppPreviewConfig.showOnlyFirstTwelveScreens
              ? context.tr('تحديد الموقع', 'Select Location')
              : context.tr('تحديد الموقع • خطوة 2 من 4', 'Select Location • Step 2/4'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: 0.5, minHeight: 5, borderRadius: BorderRadius.circular(999), color: c.electricBlue, backgroundColor: c.border),
              const SizedBox(height: 14),
              // Mobile vs Center Mode Switch
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegBtn(
                        selected: draft.deliveryMode == ServiceDeliveryMode.mobile,
                        icon: Icons.airport_shuttle,
                        label: context.tr('خدمة متنقلة في مكاني', 'Mobile Service'),
                        onTap: () => cubit.setDeliveryMode(ServiceDeliveryMode.mobile),
                      ),
                    ),
                    Expanded(
                      child: _SegBtn(
                        selected: draft.deliveryMode == ServiceDeliveryMode.center,
                        icon: Icons.storefront,
                        label: context.tr('حجز في مركز الصيانة', 'Workshop Visit'),
                        onTap: () => cubit.setDeliveryMode(ServiceDeliveryMode.center),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Interactive OSM Map
              SheroukMap(
                center: draft.location,
                zoom: 14.5,
                height: 230,
                onTap: (pos) => cubit.setLocation(pos, districtAr: context.tr('نقطة محددة على خريطة الشروق', 'Pinned on El Sherouk Map')),
                markers: [SheroukMap.pin(draft.location, Icons.location_pin, c.sosRed, size: 42)],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final first = Sherouk.districts.first;
                        cubit.setLocation(first.pos, districtAr: '${first.ar} - مدينة الشروق');
                      },
                      icon: Icon(Icons.my_location, size: 18, color: c.electricBlue),
                      label: Text(context.tr('استخدام موقعي الحالي (GPS)', 'Use Current GPS')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.pin_drop, color: c.electricBlue, size: 18),
                        const SizedBox(width: 6),
                        Text(context.tr('العنوان المرصود تلقائياً', 'Detected Location'), style: AppTypography.captionSm(c.textSecondary)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                          child: Text(context.tr('دقة 98% GPS', '98% GPS'), style: AppTypography.captionSm(c.successGreen).copyWith(fontSize: 10)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(draft.districtAr, style: AppTypography.titleSm(c.textPrimary)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _landmarkCtrl,
                      onChanged: cubit.setLandmarkNote,
                      decoration: InputDecoration(
                        labelText: context.tr('علامة مميزة أو رقم المبنى', 'Nearby landmark or gate'),
                        prefixIcon: Icon(Icons.signpost_outlined, color: c.electricBlue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(context.tr('نقاط ارتكاز شائعة قريبة منك:', 'Popular Sherouk Landmarks:'), style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Sherouk.districts.take(5).map((d) {
                  return ActionChip(
                    avatar: Icon(Icons.store, size: 16, color: c.electricBlue),
                    label: Text(context.tr(d.ar, d.en), style: AppTypography.captionSm(c.textPrimary)),
                    backgroundColor: c.cardBg,
                    side: BorderSide(color: c.border),
                    onPressed: () => cubit.setLocation(d.pos, districtAr: context.tr(d.ar, d.en)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Icon(Icons.bolt, color: c.electricBlue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('متوسط زمن الاستجابة في هذا النطاق: 15 دقيقة', 'Average response time in this zone: 15 min'),
                        style: AppTypography.captionSm(c.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TariqakPrimaryButton(
                label: context.tr('تأكيد الموقع ومتابعة', 'Confirm Location & Next'),
                icon: Icons.arrow_forward,
                onPressed: () => context.push(
                  AppPreviewConfig.showOnlyFirstTwelveScreens
                      ? AppRoutes.requestStep4
                      : AppRoutes.requestStep3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegBtn extends StatelessWidget {
  const _SegBtn({required this.selected, required this.icon, required this.label, required this.onTap});
  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? c.cardBg : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 17, color: selected ? c.electricBlue : c.textSecondary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSm(selected ? c.textPrimary : c.textSecondary)
                    .copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

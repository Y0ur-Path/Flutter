import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/vehicles_cubit.dart';
import '../widgets/add_vehicle_sheet.dart';

class MyVehiclesScreen extends StatelessWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = context.watch<VehiclesCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('مركباتي وإدارتها', 'My Vehicles'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('سياراتي المسجلة', 'Registered Vehicles'), style: AppTypography.headlineMd(c.textPrimary)),
                      Text(
                        context.tr('إدارة أسطولك لضمان سرعة وصول فنيي الشروق وطريق السويس', 'Manage your cars for faster Sherouk roadside service'),
                        style: AppTypography.captionSm(c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(999)),
                  child: Text('${state.vehicles.length}', style: AppTypography.numeric(c.electricBlue, size: 15, w: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TariqakPrimaryButton(
              label: context.tr('+ إضافة سيارة جديدة', '+ Add New Vehicle'),
              icon: Icons.add_circle_outline,
              onPressed: () => showAddOrEditVehicleSheet(context),
            ),
            const SizedBox(height: 16),
            ...state.vehicles.map((v) => Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: v.isDefault ? c.electricBlue : c.border, width: v.isDefault ? 1.8 : 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (v.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                              child: Text(context.tr('المركبة الافتراضية للإنقاذ ✓', 'Default Rescue Vehicle ✓'), style: AppTypography.captionSm(c.successGreen)),
                            )
                          else
                            Text(v.bodyType, style: AppTypography.captionSm(c.textSecondary)),
                          const Spacer(),
                          Text('${v.odometerKm} ${context.tr('كم', 'km')}', style: AppTypography.numeric(c.textSecondary, size: 13)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(v.displayName, style: AppTypography.titleSm(c.textPrimary)),
                                Text('${v.bodyType} • ${v.color}', style: AppTypography.captionSm(c.textSecondary)),
                              ],
                            ),
                          ),
                          EgyptianPlate(letters: v.plateLetters, numbers: v.plateNumbers, scale: 0.85),
                        ],
                      ),
                      const Divider(height: 20),
                      Text(context.tr('المواصفات الفنية المعتمدة لسرعة الصيانة:', 'Technical Specs:'), style: AppTypography.captionSm(c.textSecondary)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SpecPill(label: context.tr('تجديد الرخصة', 'License'), value: v.licenseExpiry),
                          _SpecPill(label: context.tr('مقاس الإطارات', 'Tires'), value: v.tireSize),
                          _SpecPill(label: context.tr('زيت المحرك', 'Engine Oil'), value: v.engineOil),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () => showAddOrEditVehicleSheet(context, existing: v),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: Text(context.tr('تعديل', 'Edit')),
                          ),
                          if (!v.isDefault)
                            TextButton.icon(
                              onPressed: () => context.read<VehiclesCubit>().setDefault(v.id),
                              icon: const Icon(Icons.radio_button_unchecked, size: 17),
                              label: Text(context.tr('تعيين كافتراضية', 'Set Default')),
                            ),
                          const Spacer(),
                          if (state.vehicles.length > 1)
                            IconButton(
                              onPressed: () => context.read<VehiclesCubit>().deleteVehicle(v.id),
                              icon: Icon(Icons.delete_outline, color: c.sosRed),
                            ),
                        ],
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _SpecPill extends StatelessWidget {
  const _SpecPill({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.captionSm(c.textSecondary).copyWith(fontSize: 10)),
          Text(value, style: AppTypography.numeric(c.textPrimary, size: 12)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../vehicles/presentation/cubit/vehicles_cubit.dart';
import '../cubit/booking_wizard_cubit.dart';

class BookingStep1VehicleScreen extends StatefulWidget {
  const BookingStep1VehicleScreen({super.key});

  @override
  State<BookingStep1VehicleScreen> createState() => _BookingStep1VehicleScreenState();
}

class _BookingStep1VehicleScreenState extends State<BookingStep1VehicleScreen> {
  bool _showAdd = false;
  String _make = 'كيا';
  final _modelCtrl = TextEditingController(text: 'سبورتاج');
  int _year = 2024;
  final _lettersCtrl = TextEditingController(text: 'س ر ق');
  final _numbersCtrl = TextEditingController(text: '5891');
  String? _err;

  @override
  void dispose() {
    _modelCtrl.dispose();
    _lettersCtrl.dispose();
    _numbersCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveNewVehicle() async {
    if (!Validators.plateLetters(_lettersCtrl.text) || !Validators.plateNumbers(_numbersCtrl.text)) {
      setState(() => _err = context.tr('أدخل حروف وأرقام اللوحة المصرية بشكل صحيح', 'Enter valid Egyptian plate letters & numbers'));
      return;
    }
    setState(() => _err = null);
    final created = await context.read<VehiclesCubit>().addVehicle(
          make: _make,
          model: _modelCtrl.text.trim().isEmpty ? 'موديل جديد' : _modelCtrl.text.trim(),
          year: _year,
          color: 'رمادي ميتاليك',
          plateLetters: _lettersCtrl.text.trim(),
          plateNumbers: _numbersCtrl.text.trim(),
        );
    if (!mounted) return;
    context.read<BookingWizardCubit>().setVehicle(created);
    setState(() => _showAdd = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final vehicles = context.watch<VehiclesCubit>().state.vehicles;
    final draft = context.watch<BookingWizardCubit>().state;
    final selected = draft.vehicle ?? (vehicles.isNotEmpty ? vehicles.first : null);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('اختيار السيارة • خطوة 1 من 4', 'Select Vehicle • Step 1/4'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: 0.25, minHeight: 5, borderRadius: BorderRadius.circular(999), color: c.electricBlue, backgroundColor: c.border),
              const SizedBox(height: 16),
              Text(context.tr('حدد سيارتك للخدمة', 'Choose Your Vehicle'), style: AppTypography.headlineMd(c.textPrimary)),
              const SizedBox(height: 4),
              Text(
                context.tr('اختر السيارة المسجلة أو أضف سيارة جديدة لضمان توافق قطع الغيار والفني بدقة.', 'Select a saved car or add a new one so the technician prepares matching tools.'),
                style: AppTypography.bodyMd(c.textSecondary),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(context.tr('المركبات المحفوظة', 'Saved Vehicles'), style: AppTypography.labelMd(c.textPrimary)),
                  const Spacer(),
                  Text('${vehicles.length} / 5', style: AppTypography.numeric(c.textSecondary, size: 13)),
                ],
              ),
              const SizedBox(height: 10),
              ...vehicles.map((v) {
                final active = selected?.id == v.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: c.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => context.read<BookingWizardCubit>().setVehicle(v),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: active ? c.electricBlue : c.border, width: active ? 2 : 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: c.electricBlue.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.directions_car, color: c.electricBlue),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(child: Text(v.displayName, style: AppTypography.titleSm(c.textPrimary))),
                                      if (v.isDefault) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(6)),
                                          child: Text(context.tr('الافتراضية', 'Default'), style: AppTypography.captionSm(c.electricBlue).copyWith(fontSize: 10)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Text('${v.color} • ${v.bodyType} • ${v.odometerKm} كم', style: AppTypography.captionSm(c.textSecondary)),
                                  const SizedBox(height: 8),
                                  EgyptianPlate(letters: v.plateLetters, numbers: v.plateNumbers, scale: 0.88),
                                ],
                              ),
                            ),
                            Icon(active ? Icons.check_circle : Icons.radio_button_unchecked, color: active ? c.electricBlue : c.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.add_circle_outline, color: c.electricBlue),
                      title: Text(context.tr('إضافة سيارة جديدة', 'Add New Vehicle'), style: AppTypography.labelMd(c.textPrimary)),
                      subtitle: Text(context.tr('سجل مركبة أخرى لتسهيل طلبات الطوارئ', 'Quick-save another car'), style: AppTypography.captionSm(c.textSecondary)),
                      trailing: Icon(_showAdd ? Icons.expand_less : Icons.expand_more),
                      onTap: () => setState(() => _showAdd = !_showAdd),
                    ),
                    if (_showAdd)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: ['كيا', 'هيونداي', 'تويوتا', 'نيسان', 'إم جي', 'شيفروليه', 'رينو']
                                  .map((m) => ChoiceChip(
                                        label: Text(m, style: AppTypography.captionSm(_make == m ? Colors.white : c.textPrimary)),
                                        selected: _make == m,
                                        selectedColor: c.electricBlue,
                                        onSelected: (_) => setState(() => _make = m),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _modelCtrl,
                                    decoration: InputDecoration(labelText: context.tr('الموديل', 'Model')),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 110,
                                  child: DropdownButtonFormField<int>(
                                    initialValue: _year,
                                    items: [2025, 2024, 2023, 2022, 2021, 2020, 2019, 2018]
                                        .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                                        .toList(),
                                    onChanged: (y) => setState(() => _year = y ?? _year),
                                    decoration: InputDecoration(labelText: context.tr('السنة', 'Year')),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _lettersCtrl,
                                    decoration: InputDecoration(labelText: context.tr('حروف اللوحة (أ ب ج)', 'Plate Letters')),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextField(
                                      controller: _numbersCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(labelText: context.tr('الأرقام (1234)', 'Numbers')),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_err != null) ...[
                              const SizedBox(height: 6),
                              Text(_err!, style: AppTypography.captionSm(c.sosRed)),
                            ],
                            const SizedBox(height: 12),
                            TariqakSecondaryButton(
                              label: context.tr('حفظ بيانات المركبة', 'Save Vehicle'),
                              icon: Icons.save_outlined,
                              onPressed: _saveNewVehicle,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('متابعة لتحديد الموقع', 'Continue to Location'),
                icon: Icons.arrow_forward,
                onPressed: () {
                  if (selected != null && draft.vehicle == null) {
                    context.read<BookingWizardCubit>().setVehicle(selected);
                  }
                  context.push(AppRoutes.requestStep2);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

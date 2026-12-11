import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../domain/vehicle_entity.dart';
import '../cubit/vehicles_cubit.dart';

Future<void> showAddOrEditVehicleSheet(BuildContext context, {VehicleEntity? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _VehicleSheetBody(existing: existing),
  );
}

class _VehicleSheetBody extends StatefulWidget {
  const _VehicleSheetBody({this.existing});
  final VehicleEntity? existing;

  @override
  State<_VehicleSheetBody> createState() => _VehicleSheetBodyState();
}

class _VehicleSheetBodyState extends State<_VehicleSheetBody> {
  late String _make = widget.existing?.make ?? 'كيا';
  late final _modelCtrl = TextEditingController(text: widget.existing?.model ?? 'سيراتو');
  late int _year = widget.existing?.year ?? 2022;
  late final _colorCtrl = TextEditingController(text: widget.existing?.color ?? 'رمادي كربوني');
  late final _lettersCtrl = TextEditingController(text: widget.existing?.plateLetters ?? 'س ر ق');
  late final _numbersCtrl = TextEditingController(text: widget.existing?.plateNumbers ?? '5891');
  late final _odoCtrl = TextEditingController(text: '${widget.existing?.odometerKm ?? 45000}');
  String? _error;

  @override
  void dispose() {
    _modelCtrl.dispose();
    _colorCtrl.dispose();
    _lettersCtrl.dispose();
    _numbersCtrl.dispose();
    _odoCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!Validators.plateLetters(_lettersCtrl.text) || !Validators.plateNumbers(_numbersCtrl.text)) {
      setState(() => _error = context.tr('تحقق من صيغة حروف وأرقام اللوحة المصرية', 'Invalid Egyptian license plate format'));
      return;
    }
    final cubit = context.read<VehiclesCubit>();
    final odo = int.tryParse(_odoCtrl.text.trim()) ?? 45000;
    if (widget.existing != null) {
      await cubit.updateVehicle(widget.existing!.copyWith(
        make: _make,
        model: _modelCtrl.text.trim(),
        year: _year,
        color: _colorCtrl.text.trim(),
        plateLetters: _lettersCtrl.text.trim(),
        plateNumbers: _numbersCtrl.text.trim(),
        odometerKm: odo,
      ));
    } else {
      await cubit.addVehicle(
        make: _make,
        model: _modelCtrl.text.trim().isEmpty ? 'سيدان' : _modelCtrl.text.trim(),
        year: _year,
        color: _colorCtrl.text.trim().isEmpty ? 'فضي' : _colorCtrl.text.trim(),
        plateLetters: _lettersCtrl.text.trim(),
        plateNumbers: _numbersCtrl.text.trim(),
        odometerKm: odo,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 6, 20, bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existing == null
                  ? context.tr('إضافة مركبة جديدة', 'Add New Vehicle')
                  : context.tr('تعديل بيانات المركبة', 'Edit Vehicle'),
              style: AppTypography.headlineMd(c.textPrimary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ['كيا', 'هيونداي', 'نيسان', 'تويوتا', 'إم جي', 'شيفروليه']
                  .map((m) => ChoiceChip(
                        label: Text(m, style: AppTypography.captionSm(_make == m ? Colors.white : c.textPrimary)),
                        selected: _make == m,
                        selectedColor: c.electricBlue,
                        onSelected: (_) => setState(() => _make = m),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: _modelCtrl, decoration: InputDecoration(labelText: context.tr('الموديل', 'Model')))),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<int>(
                    initialValue: _year,
                    items: [2026, 2025, 2024, 2023, 2022, 2021, 2020, 2019, 2018]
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
                Expanded(child: TextField(controller: _lettersCtrl, decoration: InputDecoration(labelText: context.tr('حروف اللوحة (أ ب ج)', 'Plate Letters')))),
                const SizedBox(width: 10),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _numbersCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: context.tr('الأرقام', 'Numbers')),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _colorCtrl, decoration: InputDecoration(labelText: context.tr('اللون', 'Color')))),
                const SizedBox(width: 10),
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _odoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: context.tr('العداد (كم)', 'Odometer (km)')),
                    ),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: AppTypography.captionSm(c.sosRed)),
            ],
            const SizedBox(height: 16),
            TariqakPrimaryButton(
              label: context.tr('حفظ المركبة', 'Save Vehicle'),
              icon: Icons.save_outlined,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

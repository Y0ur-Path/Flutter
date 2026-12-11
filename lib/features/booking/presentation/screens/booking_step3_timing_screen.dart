import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../services/presentation/cubit/services_cubit.dart';
import '../cubit/booking_wizard_cubit.dart';

class BookingStep3TimingScreen extends StatefulWidget {
  const BookingStep3TimingScreen({super.key});

  @override
  State<BookingStep3TimingScreen> createState() => _BookingStep3TimingScreenState();
}

class _BookingStep3TimingScreenState extends State<BookingStep3TimingScreen> {
  late final TextEditingController _notesCtrl =
      TextEditingController(text: context.read<BookingWizardCubit>().state.description);

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final draft = context.watch<BookingWizardCubit>().state;
    final cubit = context.read<BookingWizardCubit>();
    final cat = context.read<HomeCubit>().categoryById(draft.categoryId);

    const symptoms = ['مسمار بالإطار', 'الهواء منخفض جداً', 'ترصيص عجل', 'قطع جانبي بالكاوتش', 'صوت غريب'];
    const slots = ['02:00 - 04:00 م', '04:00 - 06:00 م', '06:00 - 08:00 م', 'غداً صباحاً'];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('التوقيت والتفاصيل • خطوة 3 من 4', 'Timing & Details • Step 3/4'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: 0.75, minHeight: 5, borderRadius: BorderRadius.circular(999), color: c.electricBlue, backgroundColor: c.border),
              const SizedBox(height: 14),
              // Selected service summary
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Icon(cat.icon, color: cat.accentColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('الخدمة المحددة', 'Selected Service'), style: AppTypography.captionSm(c.textSecondary)),
                          Text(context.tr(cat.titleAr, cat.titleEn), style: AppTypography.labelMd(c.textPrimary)),
                        ],
                      ),
                    ),
                    TariqakGhostButton(label: context.tr('تغيير', 'Change'), onPressed: () => context.go(AppRoutes.customerHome)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('متى تحتاج الخدمة؟', 'When do you need it?'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 10),
              _TimingOption(
                selected: draft.isImmediate,
                icon: Icons.bolt,
                color: c.electricBlue,
                title: context.tr('الآن فوراً • أسرع وصول', 'Right Now • Fastest Arrival'),
                sub: context.tr('فريق الإنقاذ متوفر • وصول متوقع: 15 - 20 دقيقة', 'Rescue team nearby • ETA 15-20 min'),
                onTap: () => cubit.setImmediate(true),
              ),
              const SizedBox(height: 10),
              _TimingOption(
                selected: !draft.isImmediate,
                icon: Icons.calendar_today,
                color: c.teal,
                title: context.tr('جدولة موعد لاحق', 'Schedule Later'),
                sub: context.tr('اختر يوماً وساعة ملائمة لصيانة هادئة أمام منزلك', 'Pick a convenient time slot'),
                onTap: () => cubit.setImmediate(false),
              ),
              if (!draft.isImmediate) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots
                      .map((s) => ChoiceChip(
                            label: Text(s, style: AppTypography.captionSm(draft.scheduledSlot == s ? Colors.white : c.textPrimary)),
                            selected: draft.scheduledSlot == s,
                            selectedColor: c.teal,
                            onSelected: (_) => cubit.setSchedule(slot: s),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 18),
              Text(context.tr('وصف العطل أو الملاحظات', 'Breakdown Symptoms & Notes'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: symptoms.map((s) {
                  final active = draft.symptoms.contains(s);
                  return FilterChip(
                    label: Text('+ $s', style: AppTypography.captionSm(active ? Colors.white : c.textPrimary)),
                    selected: active,
                    selectedColor: c.electricBlue,
                    checkmarkColor: Colors.white,
                    onSelected: (_) => cubit.toggleSymptom(s),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                maxLength: 250,
                onChanged: cubit.setDescription,
                decoration: InputDecoration(
                  hintText: context.tr('اكتب أي تفاصيل تساعد الفني في تجهيز المعدات...', 'Add details to help the technician prepare...'),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(context.tr('صور المشكلة (اختياري)', 'Issue Photos (Optional)'), style: AppTypography.labelMd(c.textPrimary)),
                  const Spacer(),
                  Text(context.tr('حد أقصى 3 صور', 'Max 3'), style: AppTypography.captionSm(c.textSecondary)),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < draft.photos.length; i++)
                    Container(
                      width: 96,
                      height: 82,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: c.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.electricBlue),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.image, color: c.electricBlue),
                                Text(draft.photos[i], style: AppTypography.captionSm(c.textPrimary).copyWith(fontSize: 10)),
                              ],
                            ),
                          ),
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: InkWell(
                              onTap: () => cubit.removePhoto(i),
                              child: Icon(Icons.close, size: 16, color: c.sosRed),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (draft.photos.length < 3)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: cubit.addMockPhoto,
                      child: Container(
                        width: 110,
                        height: 82,
                        decoration: BoxDecoration(
                          color: c.cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: c.electricBlue),
                            const SizedBox(height: 4),
                            Text(context.tr('إضافة صورة', 'Add Photo'), style: AppTypography.captionSm(c.electricBlue)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('التالي: مراجعة الطلب والتسعير', 'Next: Review & Pricing'),
                icon: Icons.arrow_forward,
                onPressed: () => context.push(AppRoutes.requestStep4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimingOption extends StatelessWidget {
  const _TimingOption({
    required this.selected,
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? color : c.border, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.labelMd(c.textPrimary)),
                    Text(sub, style: AppTypography.captionSm(c.textSecondary)),
                  ],
                ),
              ),
              Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked, color: selected ? color : c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

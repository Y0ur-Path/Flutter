import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/orders_cubit.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key, required this.orderId});
  final String orderId;

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _stars = 5;
  final Set<String> _selectedTags = {'في الموعد تماماً', 'سعر عادل وشفاف'};
  final _noteCtrl = TextEditingController();
  int _tip = 0;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final order = context.watch<OrdersCubit>().state.byId(widget.orderId);
    const tags = [
      'في الموعد تماماً',
      'تعامل راقي واحترافي',
      'سعر عادل وشفاف',
      'مهارة فنية عالية',
      'معدات نظيفة وحديثة',
      'سرعة استجابة فائقة',
    ];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('تقييم التجربة والمراجعة', 'Rate & Review'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    Icon(Icons.sentiment_very_satisfied, size: 46, color: c.electricBlue),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('كيف كانت تجربتك مع ${order?.providerName ?? 'الفني'}؟', 'How was your experience?'),
                      textAlign: TextAlign.center,
                      style: AppTypography.headlineMd(c.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('رأيك يساعدنا في الحفاظ على جودة وأمان خدمات الشروق', 'Your feedback keeps Sherouk services reliable'),
                      textAlign: TextAlign.center,
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final n = i + 1;
                        return IconButton(
                          iconSize: 38,
                          onPressed: () => setState(() => _stars = n),
                          icon: Icon(
                            n <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: n <= _stars ? c.warningAmber : c.border,
                          ),
                        );
                      }),
                    ),
                    Text(
                      _stars == 5
                          ? context.tr('خدمة ممتازة ومثالية! 🌟', 'Excellent & Seamless! 🌟')
                          : context.tr('شكراً لتقييمك ($_stars / 5)', 'Thanks for rating ($_stars / 5)'),
                      style: AppTypography.labelMd(c.electricBlue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(context.tr('ما أكثر ما أعجبك؟ (اختيار متعدد)', 'What did you like most?'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((t) {
                  final active = _selectedTags.contains(t);
                  return FilterChip(
                    label: Text(t, style: AppTypography.captionSm(active ? Colors.white : c.textPrimary)),
                    selected: active,
                    selectedColor: c.electricBlue,
                    checkmarkColor: Colors.white,
                    onSelected: (_) => setState(() => active ? _selectedTags.remove(t) : _selectedTags.add(t)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteCtrl,
                maxLines: 3,
                maxLength: 300,
                decoration: InputDecoration(
                  labelText: context.tr('ملاحظاتك الإضافية', 'Additional Notes'),
                  hintText: context.tr('اكتب رأيك في الخدمة...', 'Write your feedback...'),
                ),
              ),
              const SizedBox(height: 10),
              Text(context.tr('إكرامية اختيارية للفني (تذهب 100% للفني)', 'Optional Tip (100% goes to technician)'), style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 8),
              Row(
                children: [0, 10, 20, 30].map((amt) {
                  final active = _tip == amt;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        label: Text(amt == 0 ? context.tr('بدون', 'None') : '$amt ${context.tr('ج.م', 'EGP')}'),
                        selected: active,
                        selectedColor: c.teal,
                        labelStyle: AppTypography.captionSm(active ? Colors.white : c.textPrimary),
                        onSelected: (_) => setState(() => _tip = amt),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TariqakPrimaryButton(
                label: context.tr('إرسال التقييم وإنهاء', 'Submit Review & Finish'),
                icon: Icons.check_circle_outline,
                onPressed: () {
                  context.read<OrdersCubit>().submitReview(
                        widget.orderId,
                        stars: _stars,
                        tags: _selectedTags.toList(),
                        note: _noteCtrl.text,
                        tipAmount: _tip,
                      );
                  context.go(AppRoutes.customerOrders);
                },
              ),
              const SizedBox(height: 10),
              Center(
                child: TariqakGhostButton(
                  label: context.tr('تخطي والعودة للرئيسية', 'Skip & Return Home'),
                  onPressed: () => context.go(AppRoutes.customerHome),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

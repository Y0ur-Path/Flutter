import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/egyptian_plate.dart';
import '../../../../core/widgets/quick_chat_sheet.dart';
import '../../../../core/widgets/sherouk_map.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../cubit/provider_cubit.dart';

class ProviderOfferScreen extends StatefulWidget {
  const ProviderOfferScreen({super.key, required this.requestId});
  final String requestId;

  @override
  State<ProviderOfferScreen> createState() => _ProviderOfferScreenState();
}

class _ProviderOfferScreenState extends State<ProviderOfferScreen> {
  int? _price;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final req = context.watch<ProviderCubit>().state.requestById(widget.requestId);
    if (req == null) {
      return Scaffold(body: Center(child: Text(context.tr('الطلب غير موجود', 'Request not found'))));
    }
    final offerPrice = _price ?? req.fairSuggested;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('تفاصيل الطلب وتقديم العرض', 'Dispatch Request & Offer'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Directionality(textDirection: TextDirection.ltr, child: Text(req.id, style: AppTypography.numeric(c.electricBlue, size: 15, w: FontWeight.w700))),
                  const SizedBox(width: 8),
                  Text('• ${req.timeAgoAr}', style: AppTypography.captionSm(c.textSecondary)),
                  const Spacer(),
                  Text('${req.distanceKm} ${context.tr('كم', 'km')} (${req.etaMinutes} د)', style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              SheroukMap(
                center: req.position,
                zoom: 14.3,
                height: 165,
                showControls: false,
                markers: [SheroukMap.pin(req.position, Icons.location_pin, c.sosRed, size: 40)],
              ),
              const SizedBox(height: 12),
              // Customer & Vehicle
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(req.customerName, style: AppTypography.titleSm(c.textPrimary)),
                              Text('★ ${req.customerRating} (${req.customerReviews} ${context.tr('تقييم', 'reviews')})', style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => showQuickChatSheet(context, partnerName: req.customerName, partnerRole: context.tr('عميل طريقك', 'Customer')),
                          icon: Icon(Icons.chat_outlined, color: c.electricBlue),
                        ),
                        IconButton(
                          onPressed: () => Launchers.call(context, '+201098765432'),
                          icon: Icon(Icons.call, color: c.successGreen),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(req.vehicleName, style: AppTypography.labelMd(c.textPrimary)),
                              Text('${req.vehicleColor} • ${req.landmarkAr}', style: AppTypography.captionSm(c.textSecondary)),
                            ],
                          ),
                        ),
                        EgyptianPlate(letters: req.plateLetters, numbers: req.plateNumbers, scale: 0.8),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(req.titleAr, style: AppTypography.labelMd(req.isEmergencyFuel ? c.warningAmber : c.electricBlue)),
                    const SizedBox(height: 4),
                    Text('"${req.noteAr}"', style: AppTypography.bodyMd(c.textSecondary)),
                  ],
                ),
              ),
              if (req.isEmergencyFuel) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.warningTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.warningAmber.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.local_gas_station, color: c.warningAmber),
                          const SizedBox(width: 8),
                          Text(context.tr('تفصيل تكلفة بنزين الطوارئ', 'Emergency Fuel Breakdown'), style: AppTypography.labelMd(c.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _FuelLine(
                        context.tr('نوع وكمية الوقود', 'Fuel Grade & Volume'),
                        context.tr('بنزين ${req.fuelOctane ?? 92} • ${req.fuelLiters ?? 10} لتر (جالون أمان)', 'Octane ${req.fuelOctane ?? 92} • ${req.fuelLiters ?? 10}L'),
                      ),
                      _FuelLine(
                        context.tr('ثمن البنزين الرسمي (بإيصال المحطة)', 'Official Fuel Cost (Receipt)'),
                        '${req.estimatedFuelCost} ${context.tr('ج.م', 'EGP')}',
                      ),
                      _FuelLine(
                        context.tr('رسوم توصيل الطوارئ (عرضك)', 'Emergency Delivery Fee'),
                        '$offerPrice ${context.tr('ج.م', 'EGP')}',
                      ),
                      const Divider(height: 14),
                      _FuelLine(
                        context.tr('الإجمالي على العميل', 'Combined Customer Total'),
                        '${req.estimatedFuelCost + offerPrice} ${context.tr('ج.م', 'EGP')}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
              if (req.customerCounterPrice != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.warningTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.warningAmber.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('وصلك عرض مقابل من العميل!', 'Customer Counter-Offer Received!'), style: AppTypography.labelMd(c.textPrimary)),
                      const SizedBox(height: 4),
                      Text(
                        '${context.tr('السعر المطلوب:', 'Requested:')} ${req.customerCounterPrice} ${context.tr('ج.م', 'EGP')} • "${req.customerCounterMessage ?? ''}"',
                        style: AppTypography.bodyMd(c.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.border)),
                child: Column(
                  children: [
                    Text(
                      req.isEmergencyFuel
                          ? context.tr('رسوم توصيل الطوارئ بالشروق: ${req.fairMin} - ${req.fairMax} ج.م', 'Delivery fee range: ${req.fairMin} - ${req.fairMax} EGP')
                          : context.tr('متوسط تسعيرة الشروق: ${req.fairMin} - ${req.fairMax} ج.م', 'Sherouk Fair Range: ${req.fairMin} - ${req.fairMax} EGP'),
                      style: AppTypography.captionSm(c.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _price = (offerPrice - 10).clamp(50, 1500)),
                          icon: const Icon(Icons.remove),
                        ),
                        const SizedBox(width: 24),
                        Text('$offerPrice ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.electricBlue, size: 28, w: FontWeight.w800)),
                        const SizedBox(width: 24),
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _price = (offerPrice + 10).clamp(50, 1500)),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: <int>{if (req.customerCounterPrice != null) req.customerCounterPrice!, req.fairMin, req.fairSuggested, req.fairMax}
                          .map((p) => ChoiceChip(
                                label: Text('$p ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(offerPrice == p ? Colors.white : c.textPrimary, size: 12)),
                                selected: offerPrice == p,
                                selectedColor: c.electricBlue,
                                onSelected: (_) => setState(() => _price = p),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (req.customerCounterPrice != null) ...[
                TariqakPrimaryButton(
                  label: context.tr('قبول عرض العميل (${req.customerCounterPrice} ج.م) والبدء فوراً', 'Accept Customer Price (${req.customerCounterPrice} EGP)'),
                  icon: Icons.check_circle,
                  background: c.successGreen,
                  onPressed: () {
                    context.read<ProviderCubit>().submitOffer(req.id, req.customerCounterPrice!, acceptCounter: true);
                    context.pop();
                  },
                ),
                const SizedBox(height: 10),
              ],
              TariqakPrimaryButton(
                label: req.isEmergencyFuel
                    ? context.tr('تقديم عرض توصيل البنزين ($offerPrice ج.م توصيل)', 'Send Fuel Delivery Offer ($offerPrice EGP)')
                    : context.tr('إرسال عرض السعر ($offerPrice ج.م)', 'Submit Price Offer ($offerPrice EGP)'),
                icon: Icons.send,
                background: req.isEmergencyFuel ? c.sosRed : c.ctaBg,
                onPressed: () {
                  context.read<ProviderCubit>().submitOffer(req.id, offerPrice);
                  context.pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelLine extends StatelessWidget {
  const _FuelLine(this.label, this.val, {this.bold = false});
  final String label;
  final String val;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: AppTypography.captionSm(c.textSecondary))),
          Text(val, style: bold ? AppTypography.labelMd(c.sosRed) : AppTypography.labelMd(c.textPrimary)),
        ],
      ),
    );
  }
}

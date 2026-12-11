import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../vehicles/presentation/cubit/vehicles_cubit.dart';
import '../../domain/service_models.dart';
import '../cubit/services_cubit.dart';

enum _ProviderSort { fastest, nearest, highestRated, cheapest }

class ServiceCategoryScreen extends StatefulWidget {
  const ServiceCategoryScreen({super.key, required this.categoryId});
  final String categoryId;

  @override
  State<ServiceCategoryScreen> createState() => _ServiceCategoryScreenState();
}

class _ServiceCategoryScreenState extends State<ServiceCategoryScreen> {
  _ProviderSort _sort = _ProviderSort.fastest;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final home = context.read<HomeCubit>();
    final catId = ServiceCategoryId.values.firstWhere(
      (e) => e.name == widget.categoryId,
      orElse: () => ServiceCategoryId.tires,
    );
    final cat = home.categoryById(catId);
    final vehicle = context.read<VehiclesCubit>().state.defaultVehicle;

    final providers = List<ServiceProviderItem>.from(home.providersFor(catId));
    if (providers.isEmpty) providers.addAll(home.state.nearbyProviders);
    switch (_sort) {
      case _ProviderSort.fastest:
        providers.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
      case _ProviderSort.nearest:
        providers.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case _ProviderSort.highestRated:
        providers.sort((a, b) => b.rating.compareTo(a.rating));
      case _ProviderSort.cheapest:
        providers.sort((a, b) => a.startingPrice.compareTo(b.startingPrice));
    }

    void startMode(ServiceDeliveryMode mode) {
      context.read<BookingWizardCubit>().startBooking(catId, mode: mode, vehicle: vehicle);
      context.push(AppRoutes.requestStep1);
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr(cat.titleAr, cat.titleEn))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cat.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: cat.accentColor.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(cat.icon, color: cat.accentColor, size: 28),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: c.cardBg, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            context.tr('متوسط الاستجابة ${cat.etaMinutes} دقيقة', 'Avg ETA ${cat.etaMinutes} min'),
                            style: AppTypography.captionSm(cat.accentColor).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(context.tr(cat.titleAr, cat.titleEn), style: AppTypography.headlineMd(c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        'خدمة متاحة عند موقعك الحالي أو في أقرب مركز معتمد بمدينة الشروق ومحاور السويس.',
                        'Available at your current location or nearest verified Sherouk workshop.',
                      ),
                      style: AppTypography.bodyMd(c.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: cat.subServicesAr
                          .map((s) => Chip(
                                label: Text(s, style: AppTypography.captionSm(c.textPrimary)),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: c.cardBg,
                                side: BorderSide(color: c.border),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Dual Mode Selection Cards: Mobile vs Center
              Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      icon: Icons.airport_shuttle,
                      color: c.electricBlue,
                      title: context.tr('خدمة متنقلة لمكاني', 'Mobile to My Spot'),
                      sub: context.tr('يصلك فني مجهز أينما كنت', 'Technician arrives to you'),
                      cta: context.tr('اطلب فوراً', 'Request Now'),
                      onTap: () => startMode(ServiceDeliveryMode.mobile),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModeCard(
                      icon: Icons.calendar_month,
                      color: c.teal,
                      title: context.tr('حجز موعد بمركز', 'Book Workshop'),
                      sub: context.tr('ورشة معتمدة بدون انتظار', 'Verified Sherouk center'),
                      cta: context.tr('اختيار المركز', 'Pick Center'),
                      onTap: () => startMode(ServiceDeliveryMode.center),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(context.tr('المراكز والفنيون المتاحون', 'Available Providers'), style: AppTypography.titleSm(c.textPrimary)),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SortChip(
                      label: context.tr('الأسرع وصولاً', 'Fastest'),
                      selected: _sort == _ProviderSort.fastest,
                      onTap: () => setState(() => _sort = _ProviderSort.fastest),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      label: context.tr('الأقرب مسافة', 'Nearest'),
                      selected: _sort == _ProviderSort.nearest,
                      onTap: () => setState(() => _sort = _ProviderSort.nearest),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      label: context.tr('الأعلى تقييماً', 'Top Rated'),
                      selected: _sort == _ProviderSort.highestRated,
                      onTap: () => setState(() => _sort = _ProviderSort.highestRated),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      label: context.tr('الأقل سعراً', 'Lowest Price'),
                      selected: _sort == _ProviderSort.cheapest,
                      onTap: () => setState(() => _sort = _ProviderSort.cheapest),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...providers.map(
                (p) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              p.isMobile ? context.tr('خدمة متنقلة • مفتوح', 'Mobile • Open') : context.tr('مركز معتمد • مفتوح', 'Center • Open'),
                              style: AppTypography.captionSm(c.successGreen),
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.star, size: 16, color: c.warningAmber),
                          const SizedBox(width: 3),
                          Text('${p.rating} (${p.reviewCount})', style: AppTypography.numeric(c.textPrimary, size: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: Text(p.name, style: AppTypography.titleSm(c.textPrimary))),
                          Icon(Icons.verified, size: 18, color: c.electricBlue),
                        ],
                      ),
                      Text(
                        '${p.districtAr} • ${p.distanceKm} ${context.tr('كم', 'km')} • ${context.tr('وصول ${p.etaMinutes} د', '${p.etaMinutes} min ETA')}',
                        style: AppTypography.captionSm(c.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: p.tags
                            .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: c.surfaceElevated, borderRadius: BorderRadius.circular(8)),
                                  child: Text(t, style: AppTypography.captionSm(c.textPrimary).copyWith(fontSize: 11)),
                                ))
                            .toList(),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('يبدأ من', 'Starts from'), style: AppTypography.captionSm(c.textSecondary)),
                              Text('${p.startingPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 18, w: FontWeight.w700)),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 145,
                            child: TariqakPrimaryButton(
                              label: context.tr('طلب فوري', 'Book Now'),
                              onPressed: () => startMode(p.isMobile ? ServiceDeliveryMode.mobile : ServiceDeliveryMode.center),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.cta,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  final String cta;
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
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(title, style: AppTypography.labelMd(c.textPrimary)),
              const SizedBox(height: 2),
              Text(sub, style: AppTypography.captionSm(c.textSecondary)),
              const SizedBox(height: 10),
              Text('$cta →', style: AppTypography.captionSm(color).copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ChoiceChip(
      label: Text(label, style: AppTypography.captionSm(selected ? Colors.white : c.textPrimary)),
      selected: selected,
      selectedColor: c.electricBlue,
      backgroundColor: c.cardBg,
      side: BorderSide(color: selected ? c.electricBlue : c.border),
      onSelected: (_) => onTap(),
    );
  }
}

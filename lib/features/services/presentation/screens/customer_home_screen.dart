import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_preview_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tariqak_colors.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/sherouk_location_bar.dart';
import '../../../../core/widgets/tariqak_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../../vehicles/presentation/cubit/vehicles_cubit.dart';
import '../../domain/service_models.dart';
import '../cubit/services_cubit.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final auth = context.watch<AuthCubit>().state;
    final home = context.watch<HomeCubit>().state;
    final vehicle = context.watch<VehiclesCubit>().state.defaultVehicle;
    final activeOrder = context.watch<OrdersCubit>().state.primaryActive;
    final unread = context.watch<NotificationsCubit>().state.unreadCount;

    final userName = auth.user?.isGuest == true
        ? context.tr('زائر طريقك', 'Guest')
        : (auth.user?.name.split(' ').first ?? 'أحمد');

    void openBookingFlow(ServiceCategoryId catId) {
      if (AppPreviewConfig.showOnlyFirstSixScreens) {
        AppPreviewConfig.showNextStageMessage(context);
        return;
      }
      final wizard = context.read<BookingWizardCubit>();
      wizard.startBooking(catId, vehicle: vehicle);
      wizard.setLocation(
        home.selectedDistrict.pos,
        districtAr: context.tr(
          '${home.selectedDistrict.ar} - مدينة الشروق',
          '${home.selectedDistrict.en} - El Sherouk City',
        ),
      );
      context.push(
        AppPreviewConfig.showOnlyFirstTwelveScreens
            ? AppRoutes.requestStep2
            : AppRoutes.requestStep1,
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar: Location selector + notifications
              Row(
                children: [
                  Expanded(
                    child: SheroukLocationBar(
                      selected: home.selectedDistrict,
                      onSelected: (d) => context.read<HomeCubit>().selectDistrict(d),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Stack(
                    children: [
                      Material(
                        color: c.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => AppPreviewConfig.isPreviewMode
                              ? AppPreviewConfig.showNextStageMessage(context)
                              : context.go(AppRoutes.customerNotifications),
                          child: Container(
                            width: 52,
                            height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.border),
                            ),
                            child: Icon(Icons.notifications_outlined, color: c.textPrimary),
                          ),
                        ),
                      ),
                      if (unread > 0)
                        PositionedDirectional(
                          top: 8,
                          end: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(color: c.sosRed, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              '$unread',
                              style: AppTypography.numeric(Colors.white, size: 10, w: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Greeting + active vehicle pill
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('صباح الخير، $userName 👋', 'Good day, $userName 👋'),
                      style: AppTypography.headlineMd(c.textPrimary),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => AppPreviewConfig.isPreviewMode
                        ? AppPreviewConfig.showNextStageMessage(context)
                        : context.push(AppRoutes.vehicles),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: c.cardBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_car, size: 16, color: c.electricBlue),
                          const SizedBox(width: 6),
                          Text(
                            vehicle?.displayName ?? context.tr('أضف سيارة', 'Add Car'),
                            style: AppTypography.captionSm(c.textPrimary).copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 4),
                          Text(context.tr('تبديل', 'Switch'), style: AppTypography.captionSm(c.electricBlue)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Search bar
              TextField(
                onChanged: (v) => context.read<HomeCubit>().updateSearch(v),
                decoration: InputDecoration(
                  hintText: context.tr('ابحث عن ونش، كاوتش، غسيل، صيانة...', 'Search winch, tires, wash...'),
                  prefixIcon: Icon(Icons.search, color: c.textSecondary),
                  suffixIcon: home.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => context.read<HomeCubit>().updateSearch(''),
                        )
                      : Icon(Icons.tune, color: c.electricBlue, size: 20),
                ),
              ),
              const SizedBox(height: 16),
              // SOS Emergency Hero Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.sosRed, const Color(0xFFB71C1C)],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: c.sosRed.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            context.tr('مباشر 24/7', 'LIVE 24/7'),
                            style: AppTypography.captionSm(Colors.white).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.emergency_share, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('طوارئ وإنقاذ سريع 🚨', 'Emergency & Rapid Rescue 🚨'),
                      style: AppTypography.headlineMd(Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(
                        'ونش إنقاذ أو عطل مفاجئ؟ وصول في أقل من 15 دقيقة لطريق السويس، الإسماعيلية، ومحاور الشروق.',
                        'Breakdown or winch needed? Arrival under 15 min on Suez Rd & El Sherouk.',
                      ),
                      style: AppTypography.bodyMd(Colors.white.withValues(alpha: 0.92)),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => AppPreviewConfig.isPreviewMode
                            ? AppPreviewConfig.showNextStageMessage(context)
                            : context.push(AppRoutes.sosStep1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: c.sosRed,
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.flash_on),
                        label: Text(
                          context.tr('طلب ونش فوري ⚡', 'Request Instant Winch ⚡'),
                          style: AppTypography.labelMd(c.sosRed).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Active Order Live Banner (shows whenever an order is active)
              if (activeOrder != null) ...[
                const SizedBox(height: 14),
                Material(
                  color: c.navy,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => AppPreviewConfig.showOnlyFirstSixScreens
                        ? AppPreviewConfig.showNextStageMessage(context)
                        : context.push(AppRoutes.orderTrack(activeOrder.id)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: c.electricBlue.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.local_shipping, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('في الطريق • وصول خلال ${activeOrder.etaMinutes} دقائق', 'On the way • ${activeOrder.etaMinutes} min ETA'),
                                  style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${activeOrder.serviceTitleAr} - ${activeOrder.providerName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd(Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              // Service Categories Grid
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('خدمات السيارات السريعة', 'Quick Car Services'),
                      style: AppTypography.titleSm(c.textPrimary),
                    ),
                  ),
                  TariqakGhostButton(
                    label: context.tr('كل الخدمات', 'All Services'),
                    onPressed: () => openBookingFlow(ServiceCategoryId.tires),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: home.filteredCategories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemBuilder: (_, i) {
                  final cat = home.filteredCategories[i];
                  return _ServiceTile(
                    category: cat,
                    onTap: () {
                      if (AppPreviewConfig.showOnlyFirstSixScreens) {
                        AppPreviewConfig.showNextStageMessage(context);
                      } else if (AppPreviewConfig.showOnlyFirstTwelveScreens) {
                        openBookingFlow(cat.id);
                      } else {
                        context.push(AppRoutes.serviceCategory(cat.id.name));
                      }
                    },
                  );
                },
              ),
              const SizedBox(height: 18),
              // Exclusive Sherouk Promo Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.accentPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.accentPurple.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: c.accentPurple, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.percent, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('عرض الشروق الحصري', 'Exclusive Sherouk Offer'), style: AppTypography.labelMd(c.accentPurple)),
                          Text(
                            context.tr('خصم 20% على باقة الصيانة الدورية في الشروق', '20% off maintenance in El Sherouk'),
                            style: AppTypography.bodyMd(c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    ActionChip(
                      label: Text('TARIQAK20', style: AppTypography.numeric(c.accentPurple, size: 12)),
                      onPressed: () => Launchers.copy(
                        context,
                        'TARIQAK20',
                        message: context.tr('تم نسخ كود الخصم TARIQAK20', 'Copied TARIQAK20'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Nearby Verified Providers
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('مقدمو خدمات معتمدون بالقرب منك', 'Verified Providers Near You'),
                      style: AppTypography.titleSm(c.textPrimary),
                    ),
                  ),
                  TariqakGhostButton(
                    label: context.tr('عرض الكل', 'View All'),
                    onPressed: () => AppPreviewConfig.isPreviewMode
                        ? AppPreviewConfig.showNextStageMessage(context)
                        : context.go(AppRoutes.customerDirectory),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...home.nearbyProviders.take(3).map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _NearbyProviderCard(
                        provider: p,
                        onBook: () => openBookingFlow(p.categories.first),
                      ),
                    ),
                  ),
              if (AppPreviewConfig.showOnlyFirstSixScreens) ...[
                const SizedBox(height: 12),
                TariqakSecondaryButton(
                  label: context.tr('إعادة عرض أول 6 شاشات من البداية', 'Replay First 6 Screens'),
                  icon: Icons.replay,
                  onPressed: () => context.go(AppRoutes.roleSelection),
                ),
              ] else if (AppPreviewConfig.showOnlyFirstTwelveScreens) ...[
                const SizedBox(height: 14),
                TariqakPrimaryButton(
                  label: context.tr('متابعة رحلة طلب الخدمة (07 ← 12)', 'Continue Booking Flow (07 → 12)'),
                  icon: Icons.arrow_forward,
                  onPressed: () => openBookingFlow(ServiceCategoryId.tires),
                ),
                const SizedBox(height: 10),
                TariqakSecondaryButton(
                  label: context.tr('إعادة عرض الشاشات (01 - 12) من البداية', 'Replay Screens (01 - 12)'),
                  icon: Icons.replay,
                  onPressed: () => context.go(AppRoutes.roleSelection),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.category, required this.onTap});
  final ServiceCategory category;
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
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: category.accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(category.icon, color: category.accentColor, size: 22),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.surfaceElevated,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      context.tr(category.badgeAr, category.badgeEn),
                      style: AppTypography.captionSm(c.electricBlue).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                context.tr(category.titleAr, category.titleEn),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMd(c.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                context.tr(category.subtitleAr, category.subtitleEn),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSm(c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NearbyProviderCard extends StatelessWidget {
  const _NearbyProviderCard({required this.provider, required this.onBook});
  final ServiceProviderItem provider;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(provider.isMobile ? Icons.airport_shuttle : Icons.storefront, color: c.electricBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(provider.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.labelMd(c.textPrimary)),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.verified, size: 16, color: c.electricBlue),
                  ],
                ),
                Text(
                  '${provider.districtAr} • ${provider.distanceKm} ${context.tr('كم', 'km')} • ★ ${provider.rating}',
                  style: AppTypography.captionSm(c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${provider.startingPrice} ${context.tr('ج.م', 'EGP')}', style: AppTypography.numeric(c.textPrimary, size: 14)),
              const SizedBox(height: 4),
              InkWell(
                onTap: onBook,
                child: Text(context.tr('طلب الآن', 'Book'), style: AppTypography.captionSm(c.electricBlue).copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



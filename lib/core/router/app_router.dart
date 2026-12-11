import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/booking/presentation/screens/booking_step1_vehicle_screen.dart';
import '../../features/booking/presentation/screens/booking_step2_location_screen.dart';
import '../../features/booking/presentation/screens/booking_step3_timing_screen.dart';
import '../../features/booking/presentation/screens/booking_step4_review_screen.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/offers/presentation/screens/negotiation_screen.dart';
import '../../features/offers/presentation/screens/offer_accepted_screen.dart';
import '../../features/offers/presentation/screens/offers_list_screen.dart';
import '../../features/offers/presentation/screens/offers_radar_screen.dart';
import '../../features/orders/presentation/screens/live_tracking_screen.dart';
import '../../features/orders/presentation/screens/order_invoice_screen.dart';
import '../../features/orders/presentation/screens/orders_history_screen.dart';
import '../../features/orders/presentation/screens/payment_screen.dart';
import '../../features/orders/presentation/screens/rating_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/provider/presentation/screens/provider_account_screen.dart';
import '../../features/provider/presentation/screens/provider_dashboard_screen.dart';
import '../../features/provider/presentation/screens/provider_jobs_screen.dart';
import '../../features/provider/presentation/screens/provider_offer_screen.dart';
import '../../features/provider/presentation/screens/provider_register_screen.dart';
import '../../features/provider/presentation/screens/provider_review_status_screen.dart';
import '../../features/provider/presentation/screens/provider_reviews_screen.dart';
import '../../features/provider/presentation/screens/provider_services_screen.dart';
import '../../features/services/presentation/screens/customer_home_screen.dart';
import '../../features/services/presentation/screens/directory_screen.dart';
import '../../features/services/presentation/screens/service_category_screen.dart';
import '../../features/sos/presentation/screens/sos_active_screen.dart';
import '../../features/sos/presentation/screens/sos_step1_type_screen.dart';
import '../../features/sos/presentation/screens/sos_step2_verify_screen.dart';
import '../../features/vehicles/presentation/screens/my_vehicles_screen.dart';
import '../config/app_preview_config.dart';
import '../theme/tariqak_colors.dart';
import 'app_routes.dart';

String _dec(String? raw) => Uri.decodeComponent(raw ?? '');

GoRouter buildAppRouter({String? initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation ?? AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.roleSelection,
        builder: (_, _) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        builder: (_, _) => const OtpScreen(),
      ),

      // Customer 5-Tab Bottom Navigation Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.customerHome, builder: (_, _) => const CustomerHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.customerOrders, builder: (_, _) => const OrdersHistoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.customerDirectory, builder: (_, _) => const DirectoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.customerNotifications, builder: (_, _) => const NotificationsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.customerProfile, builder: (_, _) => const ProfileScreen()),
          ]),
        ],
      ),

      // Customer Full-Screen Pushed Flows
      GoRoute(
        path: '/services/:categoryId',
        builder: (_, state) => ServiceCategoryScreen(categoryId: state.pathParameters['categoryId'] ?? 'tires'),
      ),
      GoRoute(path: AppRoutes.requestStep1, builder: (_, _) => const BookingStep1VehicleScreen()),
      GoRoute(path: AppRoutes.requestStep2, builder: (_, _) => const BookingStep2LocationScreen()),
      GoRoute(path: AppRoutes.requestStep3, builder: (_, _) => const BookingStep3TimingScreen()),
      GoRoute(path: AppRoutes.requestStep4, builder: (_, _) => const BookingStep4ReviewScreen()),
      GoRoute(
        path: '/offers/radar/:orderId',
        builder: (_, s) => OffersRadarScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/offers/list/:orderId',
        builder: (_, s) => OffersListScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/offers/negotiate/:orderId/:offerId',
        builder: (_, s) => NegotiationScreen(
          orderId: _dec(s.pathParameters['orderId']),
          offerId: _dec(s.pathParameters['offerId']),
        ),
      ),
      GoRoute(
        path: '/offers/accepted/:orderId',
        builder: (_, s) => OfferAcceptedScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/order/:orderId/track',
        builder: (_, s) => LiveTrackingScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/order/:orderId/payment',
        builder: (_, s) => PaymentScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/order/:orderId/rate',
        builder: (_, s) => RatingScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(
        path: '/order/:orderId/invoice',
        builder: (_, s) => OrderInvoiceScreen(orderId: _dec(s.pathParameters['orderId'])),
      ),
      GoRoute(path: AppRoutes.sosStep1, builder: (_, _) => const SosStep1TypeScreen()),
      GoRoute(path: AppRoutes.sosStep2, builder: (_, _) => const SosStep2VerifyScreen()),
      GoRoute(path: AppRoutes.sosActive, builder: (_, _) => const SosActiveScreen()),
      GoRoute(path: AppRoutes.vehicles, builder: (_, _) => const MyVehiclesScreen()),

      // Provider Onboarding & 5-Tab Bottom Navigation Shell
      GoRoute(path: AppRoutes.providerRegister, builder: (_, _) => const ProviderRegisterScreen()),
      GoRoute(path: AppRoutes.providerReviewStatus, builder: (_, _) => const ProviderReviewStatusScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _ProviderShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.providerDashboard, builder: (_, _) => const ProviderDashboardScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.providerJobs, builder: (_, _) => const ProviderJobsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.providerServices, builder: (_, _) => const ProviderServicesScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.providerReviews, builder: (_, _) => const ProviderReviewsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.providerAccount, builder: (_, _) => const ProviderAccountScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/provider/request/:requestId',
        builder: (_, s) => ProviderOfferScreen(requestId: _dec(s.pathParameters['requestId'])),
      ),
    ],
  );
}

class _CustomerShell extends StatelessWidget {
  const _CustomerShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationsCubit>().state.unreadCount;
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppPreviewConfig.showOnlyFirstSixScreens
          ? null
          : NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.tr('الرئيسية', 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: context.tr('طلباتي', 'Orders'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: context.tr('المراكز', 'Directory'),
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: const Icon(Icons.notifications),
            label: context.tr('إشعارات', 'Alerts'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_circle_outlined),
            selectedIcon: const Icon(Icons.account_circle),
            label: context.tr('حسابي', 'Profile'),
          ),
        ],
      ),
    );
  }
}

class _ProviderShell extends StatelessWidget {
  const _ProviderShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppPreviewConfig.showOnlyFirstSixScreens
          ? null
          : NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fmd_bad_outlined),
            selectedIcon: const Icon(Icons.fmd_bad),
            label: context.tr('الطلبات', 'Requests'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.car_crash_outlined),
            selectedIcon: const Icon(Icons.car_crash),
            label: context.tr('العمليات', 'Jobs'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.build_circle_outlined),
            selectedIcon: const Icon(Icons.build_circle),
            label: context.tr('الخدمات', 'Services'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.star_rate_outlined),
            selectedIcon: const Icon(Icons.star_rate),
            label: context.tr('التقييمات', 'Reviews'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_circle_outlined),
            selectedIcon: const Icon(Icons.account_circle),
            label: context.tr('الحساب', 'Account'),
          ),
        ],
      ),
    );
  }
}

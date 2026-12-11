import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tariqak/core/l10n/locale_cubit.dart';
import 'package:tariqak/core/theme/theme_cubit.dart';
import 'package:tariqak/core/widgets/payment_badge.dart';
import 'package:tariqak/features/auth/data/auth_repository.dart';
import 'package:tariqak/features/auth/domain/auth_models.dart';
import 'package:tariqak/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:tariqak/features/booking/presentation/cubit/booking_wizard_cubit.dart';
import 'package:tariqak/features/offers/domain/offer_entity.dart';
import 'package:tariqak/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:tariqak/features/orders/domain/order_entity.dart';
import 'package:tariqak/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:tariqak/features/provider/presentation/cubit/provider_cubit.dart';
import 'package:tariqak/features/services/domain/service_models.dart';
import 'package:tariqak/features/sos/presentation/cubit/sos_cubit.dart';
import 'package:tariqak/features/vehicles/data/vehicles_repository.dart';
import 'package:tariqak/features/vehicles/presentation/cubit/vehicles_cubit.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('ThemeCubit & LocaleCubit', () {
    test('defaults to Light Mode and Arabic, persists toggles', () {
      final theme = ThemeCubit(prefs);
      final locale = LocaleCubit(prefs);

      expect(theme.state, ThemeMode.light);
      expect(locale.state, const Locale('ar'));

      theme.toggle();
      locale.toggle();
      expect(theme.state, ThemeMode.dark);
      expect(locale.state, const Locale('en'));
      expect(prefs.getString('theme_mode'), 'dark');
      expect(prefs.getString('locale'), 'en');
    });
  });

  group('AuthCubit', () {
    test('validates Egyptian phone, sends & verifies OTP, supports guest & role switch', () async {
      final cubit = AuthCubit(MockAuthRepository(), prefs);

      expect(await cubit.sendOtp('12345'), isFalse);
      expect(cubit.state.errorKey, 'invalid_phone');

      expect(await cubit.sendOtp('01098765432'), isTrue);
      expect(cubit.state.status, AuthStatus.otpSent);

      expect(await cubit.verifyOtp('123456'), isTrue);
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.isGuest, isFalse);

      cubit.switchRole(UserRole.provider);
      expect(cubit.state.selectedRole, UserRole.provider);
      expect(cubit.state.user?.role, UserRole.provider);

      await cubit.logout();
      expect(cubit.state.user, isNull);

      await cubit.enterAsGuest();
      expect(cubit.state.user?.isGuest, isTrue);
    });
  });

  group('VehiclesCubit', () {
    test('loads seeded vehicles, adds, sets default, and deletes', () async {
      final cubit = VehiclesCubit(MockVehiclesRepository());
      await cubit.load();
      expect(cubit.state.vehicles.length, 3);

      final added = await cubit.addVehicle(
        make: 'تويوتا',
        model: 'كورولا',
        year: 2024,
        color: 'أبيض',
        plateLetters: 'م ن ه',
        plateNumbers: '4321',
      );
      expect(cubit.state.vehicles.length, 4);

      await cubit.setDefault(added.id);
      expect(cubit.state.defaultVehicle?.id, added.id);

      await cubit.deleteVehicle(added.id);
      expect(cubit.state.vehicles.length, 3);
    });
  });

  group('BookingWizardCubit & OffersCubit', () {
    test('applies TARIQAK20 promo and enforces max 2 counter-offers', () {
      final booking = BookingWizardCubit();
      expect(booking.applyPromo('INVALID'), isFalse);
      expect(booking.state.promoError, isTrue);

      expect(booking.applyPromo('TARIQAK20'), isTrue);
      expect(booking.state.discountPercent, 20);

      final offers = OffersCubit(MockOffersRepository())..startRadar('#TQ-9001', discountPercent: 20);
      offers.revealAll();
      expect(offers.state.offers.length, 4);

      offers.setSort(OfferSort.cheapest);
      final first = offers.state.sortedOffers.first;
      expect(first.discountedPrice <= offers.state.sortedOffers.last.discountedPrice, isTrue);

      // Too low price rejected (count=1), reasonable price accepted (count=2), 3rd blocked
      expect(offers.submitCounterOffer(first.id, 30), isFalse);
      expect(offers.submitCounterOffer(first.id, (first.originalPrice * 0.85).round()), isTrue);
      expect(offers.submitCounterOffer(first.id, 100), isFalse);
    });
  });

  group('OrdersCubit', () {
    test('creates order, advances stages, validates digital ref, and saves review', () {
      final orders = OrdersCubit(MockOrdersRepository());
      final offers = OffersCubit(MockOffersRepository())..startRadar('#TQ-9900');
      final offer = offers.state.offers.first;
      const draft = BookingDraft(categoryId: ServiceCategoryId.tires);

      final created = orders.createFromOffer(
        orderId: '#TQ-9900',
        draft: draft,
        offer: offer,
        serviceTitleAr: 'تغيير وإصلاح كاوتش',
      );
      expect(created.status, OrderStatus.enRoute);

      orders.advanceStage('#TQ-9900');
      expect(orders.state.byId('#TQ-9900')?.status, OrderStatus.inProgress);

      expect(orders.completePayment('#TQ-9900', method: PayMethod.vodafoneCash, reference: '123'), isFalse);
      expect(orders.completePayment('#TQ-9900', method: PayMethod.vodafoneCash, reference: 'VF99887766'), isTrue);
      expect(orders.state.byId('#TQ-9900')?.status, OrderStatus.completed);

      orders.submitReview('#TQ-9900', stars: 5, tags: ['سعر عادل وشفاف'], tipAmount: 20);
      expect(orders.state.byId('#TQ-9900')?.tipAmount, 20);
    });
  });

  group('SosCubit & ProviderCubit', () {
    test('SOS quick verification & fuel options + Provider emergency fuel service & offer', () {
      final sos = SosCubit();
      sos.selectBreakdown(SosBreakdown.fuel);
      sos.setFuelOptions(octane: 95, liters: 20);
      expect(sos.state.fuelOctane, 95);
      expect(sos.state.fuelLiters, 20);

      expect(sos.sendQuickOtp('01012345678'), isTrue);
      expect(sos.dispatchNow(code: '12'), isFalse);
      expect(sos.dispatchNow(code: '1234'), isTrue);
      expect(sos.state.activeDispatch, isTrue);

      final provider = ProviderCubit();
      expect(provider.state.emergencyFuelEnabled, isTrue);
      provider.setFuelCapabilities(octane95: false, maxLiters: 10);
      expect(provider.state.supportsOctane95, isFalse);
      expect(provider.state.maxFuelLiters, 10);

      provider.setRequestFilter('fuel');
      expect(provider.state.filteredRequests.length, 1);
      expect(provider.state.filteredRequests.first.id, '#TQ-8853');

      final beforeEarnings = provider.state.netEarningsToday;
      provider.submitOffer('#TQ-8842', 100, acceptCounter: true);
      expect(provider.state.netEarningsToday, beforeEarnings + 100);
    });
  });
}

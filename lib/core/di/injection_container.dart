import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/booking/presentation/cubit/booking_wizard_cubit.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/offers/presentation/cubit/offers_cubit.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';
import '../../features/provider/presentation/cubit/provider_cubit.dart';
import '../../features/services/data/services_repository.dart';
import '../../features/services/presentation/cubit/services_cubit.dart';
import '../../features/sos/presentation/cubit/sos_cubit.dart';
import '../../features/vehicles/data/vehicles_repository.dart';
import '../../features/vehicles/presentation/cubit/vehicles_cubit.dart';
import '../l10n/locale_cubit.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies({SharedPreferences? prefs}) async {
  if (sl.isRegistered<SharedPreferences>()) return;

  final sp = prefs ?? await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sp);

  // Repositories
  sl.registerLazySingleton<AuthRepository>(() => MockAuthRepository());
  sl.registerLazySingleton<VehiclesRepository>(() => MockVehiclesRepository());
  sl.registerLazySingleton<ServicesRepository>(() => MockServicesRepository());
  sl.registerLazySingleton<OffersRepository>(() => MockOffersRepository());
  sl.registerLazySingleton<OrdersRepository>(() => MockOrdersRepository());

  // App-wide Cubits
  sl.registerLazySingleton(() => ThemeCubit(sl()));
  sl.registerLazySingleton(() => LocaleCubit(sl()));
  sl.registerLazySingleton(() => AuthCubit(sl(), sl()));
  sl.registerLazySingleton(() => VehiclesCubit(sl()));
  sl.registerLazySingleton(() => HomeCubit(sl()));
  sl.registerLazySingleton(() => DirectoryCubit(sl()));
  sl.registerLazySingleton(() => BookingWizardCubit());
  sl.registerLazySingleton(() => OffersCubit(sl()));
  sl.registerLazySingleton(() => OrdersCubit(sl()));
  sl.registerLazySingleton(() => SosCubit());
  sl.registerLazySingleton(() => NotificationsCubit());
  sl.registerLazySingleton(() => ProviderCubit());
}

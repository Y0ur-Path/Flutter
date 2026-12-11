import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection_container.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/booking/presentation/cubit/booking_wizard_cubit.dart';
import 'features/notifications/presentation/cubit/notifications_cubit.dart';
import 'features/offers/presentation/cubit/offers_cubit.dart';
import 'features/orders/presentation/cubit/orders_cubit.dart';
import 'features/provider/presentation/cubit/provider_cubit.dart';
import 'features/services/presentation/cubit/services_cubit.dart';
import 'features/sos/presentation/cubit/sos_cubit.dart';
import 'features/vehicles/presentation/cubit/vehicles_cubit.dart';

class TariqakApp extends StatefulWidget {
  const TariqakApp({super.key, this.initialLocation});

  final String? initialLocation;

  @override
  State<TariqakApp> createState() => _TariqakAppState();
}

class _TariqakAppState extends State<TariqakApp> {
  late final GoRouter _router = buildAppRouter(initialLocation: widget.initialLocation);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<VehiclesCubit>.value(value: sl<VehiclesCubit>()),
        BlocProvider<HomeCubit>.value(value: sl<HomeCubit>()),
        BlocProvider<DirectoryCubit>.value(value: sl<DirectoryCubit>()),
        BlocProvider<BookingWizardCubit>.value(value: sl<BookingWizardCubit>()),
        BlocProvider<OffersCubit>.value(value: sl<OffersCubit>()),
        BlocProvider<OrdersCubit>.value(value: sl<OrdersCubit>()),
        BlocProvider<SosCubit>.value(value: sl<SosCubit>()),
        BlocProvider<NotificationsCubit>.value(value: sl<NotificationsCubit>()),
        BlocProvider<ProviderCubit>.value(value: sl<ProviderCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                title: 'طريقك - Tariqak',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                locale: locale,
                supportedLocales: const [Locale('ar'), Locale('en')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                routerConfig: _router,
              );
            },
          );
        },
      ),
    );
  }
}

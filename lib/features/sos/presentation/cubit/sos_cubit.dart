import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/utils/validators.dart';

enum SosBreakdown { puncture, battery, fuel, mechanical, accident, winch }

extension SosBreakdownX on SosBreakdown {
  String titleAr() => switch (this) {
        SosBreakdown.puncture => 'بنشر / انفجار إطار',
        SosBreakdown.battery => 'نفاد البطارية',
        SosBreakdown.fuel => 'نفاد الوقود',
        SosBreakdown.mechanical => 'عطل ميكانيكي / كهربائي',
        SosBreakdown.accident => 'حادث تصادم',
        SosBreakdown.winch => 'طلب ونش إنقاذ فوري',
      };

  String titleEn() => switch (this) {
        SosBreakdown.puncture => 'Tire Puncture / Blowout',
        SosBreakdown.battery => 'Dead Battery',
        SosBreakdown.fuel => 'Out of Fuel',
        SosBreakdown.mechanical => 'Mechanical / Electrical',
        SosBreakdown.accident => 'Road Collision',
        SosBreakdown.winch => 'Immediate Hydraulic Winch',
      };

  String etaBadgeAr() => switch (this) {
        SosBreakdown.puncture => '10-15 دقيقة',
        SosBreakdown.battery => '12 دقيقة',
        SosBreakdown.fuel => 'توصيل 15 د',
        SosBreakdown.mechanical => 'فحص موقعي',
        SosBreakdown.accident => 'أولوية قصوى',
        SosBreakdown.winch => 'ونش هيدروليك',
      };

  IconData icon() => switch (this) {
        SosBreakdown.puncture => Icons.tire_repair,
        SosBreakdown.battery => Icons.battery_charging_full,
        SosBreakdown.fuel => Icons.local_gas_station,
        SosBreakdown.mechanical => Icons.car_repair,
        SosBreakdown.accident => Icons.car_crash,
        SosBreakdown.winch => Icons.rv_hookup,
      };
}

class SosState extends Equatable {
  const SosState({
    this.breakdown = SosBreakdown.winch,
    this.fuelOctane = 92,
    this.fuelLiters = 10,
    this.location = const LatLng(30.1060, 31.6350),
    this.locationLabel = 'ك 37 مدخل الشروق 2 - طريق السويس',
    this.phone = '',
    this.otpSent = false,
    this.verified = false,
    this.plateOptional = '',
    this.vehicleOptional = '',
    this.activeDispatch = false,
    this.winchPos = const LatLng(30.1180, 31.6190),
    this.etaMinutes = 8,
    this.distanceKm = 2.1,
    this.driverName = 'كابتن عصام سالم',
    this.driverRating = 4.9,
    this.driverReviews = 185,
    this.winchPlateLetters = 'س و ب',
    this.winchPlateNumbers = '8492',
    this.errorKey,
  });

  final SosBreakdown breakdown;
  final int fuelOctane;
  final int fuelLiters;
  final LatLng location;
  final String locationLabel;
  final String phone;
  final bool otpSent;
  final bool verified;
  final String plateOptional;
  final String vehicleOptional;
  final bool activeDispatch;
  final LatLng winchPos;
  final int etaMinutes;
  final double distanceKm;
  final String driverName;
  final double driverRating;
  final int driverReviews;
  final String winchPlateLetters;
  final String winchPlateNumbers;
  final String? errorKey;

  SosState copyWith({
    SosBreakdown? breakdown,
    int? fuelOctane,
    int? fuelLiters,
    LatLng? location,
    String? locationLabel,
    String? phone,
    bool? otpSent,
    bool? verified,
    String? plateOptional,
    String? vehicleOptional,
    bool? activeDispatch,
    LatLng? winchPos,
    int? etaMinutes,
    double? distanceKm,
    String? driverName,
    String? errorKey,
    bool clearError = false,
  }) =>
      SosState(
        breakdown: breakdown ?? this.breakdown,
        fuelOctane: fuelOctane ?? this.fuelOctane,
        fuelLiters: fuelLiters ?? this.fuelLiters,
        location: location ?? this.location,
        locationLabel: locationLabel ?? this.locationLabel,
        phone: phone ?? this.phone,
        otpSent: otpSent ?? this.otpSent,
        verified: verified ?? this.verified,
        plateOptional: plateOptional ?? this.plateOptional,
        vehicleOptional: vehicleOptional ?? this.vehicleOptional,
        activeDispatch: activeDispatch ?? this.activeDispatch,
        winchPos: winchPos ?? this.winchPos,
        etaMinutes: etaMinutes ?? this.etaMinutes,
        distanceKm: distanceKm ?? this.distanceKm,
        driverName: driverName ?? this.driverName,
        driverRating: driverRating,
        driverReviews: driverReviews,
        winchPlateLetters: winchPlateLetters,
        winchPlateNumbers: winchPlateNumbers,
        errorKey: clearError ? null : (errorKey ?? this.errorKey),
      );

  @override
  List<Object?> get props => [
        breakdown,
        fuelOctane,
        fuelLiters,
        location,
        locationLabel,
        phone,
        otpSent,
        verified,
        activeDispatch,
        winchPos,
        etaMinutes,
        driverName,
        errorKey,
      ];
}

class SosCubit extends Cubit<SosState> {
  SosCubit() : super(const SosState());

  void selectBreakdown(SosBreakdown b) => emit(state.copyWith(breakdown: b, clearError: true));

  void setFuelOptions({int? octane, int? liters}) => emit(state.copyWith(
        fuelOctane: octane ?? state.fuelOctane,
        fuelLiters: liters ?? state.fuelLiters,
      ));

  void updateLocation(LatLng p, {String? label}) =>
      emit(state.copyWith(location: p, locationLabel: label ?? state.locationLabel));

  bool sendQuickOtp(String rawPhone) {
    if (!Validators.egyptianPhone(rawPhone)) {
      emit(state.copyWith(errorKey: 'invalid_phone'));
      return false;
    }
    emit(state.copyWith(phone: Validators.normalizePhone(rawPhone), otpSent: true, clearError: true));
    return true;
  }

  bool dispatchNow({
    required String code,
    String plate = '',
    String vehicle = '',
    bool skipOtp = false,
  }) {
    if (!skipOtp && !Validators.otp(code, length: 4)) {
      emit(state.copyWith(errorKey: 'invalid_sos_otp'));
      return false;
    }
    emit(state.copyWith(
      verified: true,
      activeDispatch: true,
      plateOptional: plate,
      vehicleOptional: vehicle,
      etaMinutes: 8,
      distanceKm: 2.1,
      clearError: true,
    ));
    return true;
  }

  void switchWinch() {
    final isFirst = state.driverName == 'كابتن عصام سالم';
    emit(state.copyWith(
      driverName: isFirst ? 'كابتن حسام النجار' : 'كابتن عصام سالم',
      etaMinutes: isFirst ? 6 : 8,
      distanceKm: isFirst ? 1.6 : 2.1,
      winchPos: LatLng(state.location.latitude + 0.008, state.location.longitude - 0.008),
    ));
  }

  void clearSos() => emit(const SosState());
}

import 'package:equatable/equatable.dart';

class VehicleEntity extends Equatable {
  const VehicleEntity({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.bodyType,
    required this.plateLetters,
    required this.plateNumbers,
    required this.odometerKm,
    this.licenseExpiry = '11 / 2026',
    this.tireSize = '205/55 R16',
    this.engineOil = '5W-30 SN',
    this.isDefault = false,
  });

  final String id;
  final String make;
  final String model;
  final int year;
  final String color;
  final String bodyType;
  final String plateLetters;
  final String plateNumbers;
  final int odometerKm;
  final String licenseExpiry;
  final String tireSize;
  final String engineOil;
  final bool isDefault;

  String get displayName => '$make $model $year';

  VehicleEntity copyWith({
    String? id,
    String? make,
    String? model,
    int? year,
    String? color,
    String? bodyType,
    String? plateLetters,
    String? plateNumbers,
    int? odometerKm,
    String? licenseExpiry,
    String? tireSize,
    String? engineOil,
    bool? isDefault,
  }) =>
      VehicleEntity(
        id: id ?? this.id,
        make: make ?? this.make,
        model: model ?? this.model,
        year: year ?? this.year,
        color: color ?? this.color,
        bodyType: bodyType ?? this.bodyType,
        plateLetters: plateLetters ?? this.plateLetters,
        plateNumbers: plateNumbers ?? this.plateNumbers,
        odometerKm: odometerKm ?? this.odometerKm,
        licenseExpiry: licenseExpiry ?? this.licenseExpiry,
        tireSize: tireSize ?? this.tireSize,
        engineOil: engineOil ?? this.engineOil,
        isDefault: isDefault ?? this.isDefault,
      );

  factory VehicleEntity.fromJson(Map<String, dynamic> j) => VehicleEntity(
        id: j['id'] as String,
        make: j['make'] as String,
        model: j['model'] as String,
        year: j['year'] as int,
        color: j['color'] as String,
        bodyType: j['body_type'] as String? ?? 'سيدان',
        plateLetters: j['plate_letters'] as String,
        plateNumbers: j['plate_numbers'] as String,
        odometerKm: j['odometer_km'] as int? ?? 0,
        licenseExpiry: j['license_expiry'] as String? ?? '11 / 2026',
        tireSize: j['tire_size'] as String? ?? '205/55 R16',
        engineOil: j['engine_oil'] as String? ?? '5W-30 SN',
        isDefault: j['is_default'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'make': make,
        'model': model,
        'year': year,
        'color': color,
        'body_type': bodyType,
        'plate_letters': plateLetters,
        'plate_numbers': plateNumbers,
        'odometer_km': odometerKm,
        'license_expiry': licenseExpiry,
        'tire_size': tireSize,
        'engine_oil': engineOil,
        'is_default': isDefault,
      };

  @override
  List<Object?> get props => [
        id,
        make,
        model,
        year,
        color,
        bodyType,
        plateLetters,
        plateNumbers,
        odometerKm,
        licenseExpiry,
        tireSize,
        engineOil,
        isDefault,
      ];
}

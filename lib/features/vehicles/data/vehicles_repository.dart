import '../domain/vehicle_entity.dart';

abstract class VehiclesRepository {
  Future<List<VehicleEntity>> fetchVehicles();
  Future<VehicleEntity> addVehicle(VehicleEntity vehicle);
  Future<VehicleEntity> updateVehicle(VehicleEntity vehicle);
  Future<void> deleteVehicle(String id);
  Future<void> setDefaultVehicle(String id);
}

class MockVehiclesRepository implements VehiclesRepository {
  final List<VehicleEntity> _items = [
    const VehicleEntity(
      id: 'veh-1',
      make: 'كيا',
      model: 'سيراتو',
      year: 2021,
      color: 'فضي ميتاليك',
      bodyType: 'سيدان',
      plateLetters: 'أ ب ج',
      plateNumbers: '1234',
      odometerKm: 65000,
      licenseExpiry: '11 / 2026',
      tireSize: '205/55 R16',
      engineOil: '5W-30 SN',
      isDefault: true,
    ),
    const VehicleEntity(
      id: 'veh-2',
      make: 'هيونداي',
      model: 'إلنترا',
      year: 2019,
      color: 'أبيض ناصع',
      bodyType: 'سيدان',
      plateLetters: 'س ص ع',
      plateNumbers: '8765',
      odometerKm: 112400,
      licenseExpiry: '04 / 2027',
      tireSize: '195/65 R15',
      engineOil: '5W-20 SP',
    ),
    const VehicleEntity(
      id: 'veh-3',
      make: 'نيسان',
      model: 'قشقاي',
      year: 2023,
      color: 'كحلي ميتاليك',
      bodyType: 'SUV',
      plateLetters: 'ق ن د',
      plateNumbers: '3192',
      odometerKm: 24000,
      licenseExpiry: '08 / 2028',
      tireSize: '215/60 R17',
      engineOil: '5W-30 SP',
    ),
  ];

  @override
  Future<List<VehicleEntity>> fetchVehicles() async => List.unmodifiable(_items);

  @override
  Future<VehicleEntity> addVehicle(VehicleEntity vehicle) async {
    if (vehicle.isDefault) {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _items[i].copyWith(isDefault: false);
      }
    }
    _items.add(vehicle);
    return vehicle;
  }

  @override
  Future<VehicleEntity> updateVehicle(VehicleEntity vehicle) async {
    final idx = _items.indexWhere((v) => v.id == vehicle.id);
    if (idx >= 0) _items[idx] = vehicle;
    return vehicle;
  }

  @override
  Future<void> deleteVehicle(String id) async {
    _items.removeWhere((v) => v.id == id);
    if (_items.isNotEmpty && !_items.any((v) => v.isDefault)) {
      _items[0] = _items[0].copyWith(isDefault: true);
    }
  }

  @override
  Future<void> setDefaultVehicle(String id) async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isDefault: _items[i].id == id);
    }
  }
}

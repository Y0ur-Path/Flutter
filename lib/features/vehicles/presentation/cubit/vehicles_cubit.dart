import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../data/vehicles_repository.dart';
import '../../domain/vehicle_entity.dart';

class VehiclesState extends Equatable {
  const VehiclesState({this.vehicles = const [], this.loading = false});

  final List<VehicleEntity> vehicles;
  final bool loading;

  VehicleEntity? get defaultVehicle {
    if (vehicles.isEmpty) return null;
    return vehicles.firstWhere((v) => v.isDefault, orElse: () => vehicles.first);
  }

  VehiclesState copyWith({List<VehicleEntity>? vehicles, bool? loading}) =>
      VehiclesState(vehicles: vehicles ?? this.vehicles, loading: loading ?? this.loading);

  @override
  List<Object?> get props => [vehicles, loading];
}

class VehiclesCubit extends Cubit<VehiclesState> {
  VehiclesCubit(this._repo) : super(const VehiclesState()) {
    load();
  }

  final VehiclesRepository _repo;
  final _uuid = const Uuid();

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final list = await _repo.fetchVehicles();
    emit(VehiclesState(vehicles: list, loading: false));
  }

  Future<VehicleEntity> addVehicle({
    required String make,
    required String model,
    required int year,
    required String color,
    required String plateLetters,
    required String plateNumbers,
    String bodyType = 'سيدان',
    int odometerKm = 45000,
    bool makeDefault = false,
  }) async {
    final created = VehicleEntity(
      id: 'veh-${_uuid.v4().substring(0, 6)}',
      make: make,
      model: model,
      year: year,
      color: color,
      bodyType: bodyType,
      plateLetters: plateLetters,
      plateNumbers: plateNumbers,
      odometerKm: odometerKm,
      isDefault: makeDefault || state.vehicles.isEmpty,
    );
    await _repo.addVehicle(created);
    await load();
    return created;
  }

  Future<void> updateVehicle(VehicleEntity vehicle) async {
    await _repo.updateVehicle(vehicle);
    await load();
  }

  Future<void> deleteVehicle(String id) async {
    await _repo.deleteVehicle(id);
    await load();
  }

  Future<void> setDefault(String id) async {
    await _repo.setDefaultVehicle(id);
    await load();
  }
}

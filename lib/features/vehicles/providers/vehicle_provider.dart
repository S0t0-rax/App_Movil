import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/core/providers/api_providers.dart';
import 'package:movil_app/data/models/car_model.dart';

class VehicleState {
  final List<CarModel> cars;
  final bool isLoading;
  final String? error;

  VehicleState({this.cars = const [], this.isLoading = false, this.error});

  VehicleState copyWith({List<CarModel>? cars, bool? isLoading, String? error}) {
    return VehicleState(
      cars: cars ?? this.cars,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class VehicleNotifier extends StateNotifier<VehicleState> {
  final Ref ref;

  VehicleNotifier(this.ref) : super(VehicleState());

  Future<void> fetchCars() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final cars = await ref.read(vehicleRepositoryProvider).getMyCars();
      state = state.copyWith(cars: cars, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error al cargar vehículos: ${e.toString()}');
    }
  }

  Future<void> addCar(CarModel car) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final newCar = await ref.read(vehicleRepositoryProvider).registerCar(car);
      state = state.copyWith(cars: [...state.cars, newCar], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error al añadir vehículo: ${e.toString()}');
    }
  }

  Future<void> updateCar(int id, CarModel carData) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final updatedCar = await ref.read(vehicleRepositoryProvider).updateCar(id, carData);
      state = state.copyWith(
        cars: state.cars.map((c) => c.id == id ? updatedCar : c).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error al actualizar vehículo: ${e.toString()}');
    }
  }

  Future<void> deleteCar(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await ref.read(vehicleRepositoryProvider).deleteCar(id);
      state = state.copyWith(
        cars: state.cars.where((c) => c.id != id).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error al eliminar vehículo: ${e.toString()}');
    }
  }
}

final vehicleStateProvider = StateNotifierProvider<VehicleNotifier, VehicleState>((ref) {
  return VehicleNotifier(ref);
});

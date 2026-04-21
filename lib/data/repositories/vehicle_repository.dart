import 'package:movil_app/core/constants/api_constants.dart';
import 'package:movil_app/core/network/api_client.dart';
import 'package:movil_app/data/models/car_model.dart';

class VehicleRepository {
  final ApiClient _apiClient;

  VehicleRepository(this._apiClient);

  Future<List<CarModel>> getMyCars() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.cars);
      return (response.data as List).map((c) => CarModel.fromJson(c)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<CarModel> registerCar(CarModel car) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.cars,
        data: car.toJson(),
      );
      return CarModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<CarModel> updateCar(int id, CarModel car) async {
    try {
      final response = await _apiClient.dio.put(
        '${ApiConstants.cars}$id',

        data: car.toJson(),
      );
      return CarModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCar(int id) async {
    try {
      await _apiClient.dio.delete('${ApiConstants.cars}$id');

    } catch (e) {
      rethrow;
    }
  }
}


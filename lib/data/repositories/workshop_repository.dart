import 'package:movil_app/core/network/api_client.dart';
import 'package:movil_app/data/models/workshop_model.dart';

class WorkshopRepository {
  final ApiClient _apiClient;

  WorkshopRepository(this._apiClient);

  Future<List<WorkshopModel>> getWorkshops() async {
    try {
      final response = await _apiClient.dio.get('/api/v1/workshops/');
      return (response.data as List)
          .map((w) => WorkshopModel.fromJson(w))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<NearbyWorkshop>> getNearbyWorkshops(double lat, double lng, {double radius = 10000}) async {
    try {
      final response = await _apiClient.dio.get(
        '/api/v1/workshops/nearby',
        queryParameters: {
          'latitude': lat,
          'longitude': lng,
          'radius_meters': radius,
        },
      );
      return (response.data as List)
          .map((w) => NearbyWorkshop.fromJson(w))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}

class NearbyWorkshop {
  final WorkshopModel workshop;
  final double distanceMeters;

  NearbyWorkshop({required this.workshop, required this.distanceMeters});

  factory NearbyWorkshop.fromJson(Map<String, dynamic> json) {
    return NearbyWorkshop(
      workshop: WorkshopModel.fromJson(json),
      distanceMeters: (json['distance_meters'] as num).toDouble(),
    );
  }
}

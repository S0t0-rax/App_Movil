import 'dart:io';
import 'package:dio/dio.dart';
import 'package:movil_app/core/constants/api_constants.dart';
import 'package:movil_app/core/network/api_client.dart';

class IncidentRepository {
  final ApiClient _apiClient;

  IncidentRepository(this._apiClient);

  Future<Map<String, dynamic>> reportIncident({
    required int carId,
    required double lat,
    required double lng,
    String? description,
    String? addressReference,
    int? workshopId,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/api/v1/incidents/',
        data: {
          'car_id': carId,
          'latitude': lat,
          'longitude': lng,
          'description': description,
          'address_reference': addressReference,
          'workshop_id': workshopId,
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> uploadPhoto(int incidentId, File imageFile) async {
    try {
      final fileName = imageFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      await _apiClient.dio.post(
        '/api/v1/incidents/$incidentId/photos',
        data: formData,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getMyIncidents() async {
    try {
      final response = await _apiClient.dio.get('/api/v1/incidents/');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getMechanicTasks() async {
    try {
      final response = await _apiClient.dio.get('/api/v1/incidents/mechanic/tasks');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateServiceOrder(int orderId, Map<String, dynamic> data) async {
    try {
      await _apiClient.dio.patch('/api/v1/service-orders/$orderId', data: data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateIncidentStatus(int incidentId, String status) async {
    try {
      await _apiClient.dio.patch('/api/v1/incidents/$incidentId', data: {'status': status});
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateIncident(int incidentId, Map<String, dynamic> data) async {
    try {
      await _apiClient.dio.patch('/api/v1/incidents/$incidentId', data: data);
    } catch (e) {
      rethrow;
    }
  }
}

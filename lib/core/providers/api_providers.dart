import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/core/network/api_client.dart';
import 'package:movil_app/data/repositories/auth_repository.dart';
import 'package:movil_app/data/repositories/incident_repository.dart';
import 'package:movil_app/data/repositories/vehicle_repository.dart';
import 'package:movil_app/data/repositories/workshop_repository.dart';


final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepository(apiClient);
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return VehicleRepository(apiClient);
});

final incidentRepositoryProvider = Provider<IncidentRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return IncidentRepository(apiClient);
});

final workshopRepositoryProvider = Provider<WorkshopRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WorkshopRepository(apiClient);
});


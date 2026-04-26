import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/core/providers/api_providers.dart';
import 'package:movil_app/data/models/incident_model.dart';

final myIncidentsProvider = FutureProvider<List<IncidentModel>>((ref) async {
  final repo = ref.watch(incidentRepositoryProvider);
  final data = await repo.getMyIncidents();
  return data.map((e) => IncidentModel.fromJson(e)).toList();
});

final mechanicTasksProvider = FutureProvider<List<IncidentModel>>((ref) async {
  final repo = ref.watch(incidentRepositoryProvider);
  final data = await repo.getMechanicTasks();
  return data.map((e) => IncidentModel.fromJson(e)).toList();
});

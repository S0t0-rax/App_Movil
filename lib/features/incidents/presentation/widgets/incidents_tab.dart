import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/features/incidents/presentation/pages/report_emergency_page.dart';
import 'package:movil_app/features/incidents/providers/incident_provider.dart';
import 'package:movil_app/data/models/incident_model.dart';
import 'package:movil_app/core/providers/api_providers.dart';
import 'package:movil_app/data/models/workshop_model.dart';
import 'package:movil_app/data/repositories/workshop_repository.dart';
import 'package:movil_app/data/models/workshop_model.dart';

class IncidentsTab extends ConsumerWidget {
  const IncidentsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildEmergencyCard(context),
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mis Solicitudes Activas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ref.watch(myIncidentsProvider).when(
              data: (incidents) {
                final active = incidents.where((i) => i.status != 'resolved' && i.status != 'cancelled' && i.status != 'rejected').toList();
                
                if (active.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(myIncidentsProvider);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.5,
                        alignment: Alignment.center,
                        child: const Text(
                          'No tienes solicitudes activas en este momento.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                  );
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(myIncidentsProvider);
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: active.length,
                    itemBuilder: (context, index) {
                      final incident = active[index];
                      return _buildIncidentCard(context, ref, incident);
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncidentCard(BuildContext context, WidgetRef ref, IncidentModel incident) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Solicitud #${incident.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(incident.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getStatusColor(incident.status)),
                  ),
                  child: Text(
                    incident.statusText.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(incident.status),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (incident.description != null && incident.description!.isNotEmpty) ...[
              Text(
                incident.description!,
                style: const TextStyle(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
            ],
            
            if (incident.workshopName != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.build_circle, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Taller: ${incident.workshopName}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ],
              ),
              if (incident.mechanicName != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(
                      'Mecánico: ${incident.mechanicName}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.directions_car, size: 20, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          incident.arrivalStatusText,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.search, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Esperando que un taller acepte...',
                    style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
            if (incident.status == 'open') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showChangeWorkshopSheet(context, ref, incident),
                  icon: const Icon(Icons.edit_location_alt, size: 18),
                  label: const Text('Cambiar Taller Preferencial'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'open': return Colors.orange;
      case 'assigned': return Colors.blue;
      case 'in_progress': return Colors.purple;
      case 'resolved': return Colors.green;
      case 'cancelled': 
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  Widget _buildEmergencyCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.emergency, color: Colors.red, size: 50),
            const SizedBox(height: 12),
            const Text(
              '¿Necesitas Auxilio Mecánico?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 8),
            const Text(
              'Reporta un accidente o falla mecánica ahora para recibir asistencia inmediata.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.redAccent),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const ReportEmergencyPage()),
                );
              },
              icon: const Icon(Icons.warning_amber_rounded),
              label: const Text('REPORTAR EMERGENCIA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeWorkshopSheet(BuildContext context, WidgetRef ref, IncidentModel incident) {
    if (incident.latitude == null || incident.longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No hay ubicación para esta solicitud.')));
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _ChangeWorkshopSheet(incident: incident),
    );
  }
}

class _ChangeWorkshopSheet extends ConsumerStatefulWidget {
  final IncidentModel incident;
  const _ChangeWorkshopSheet({required this.incident});

  @override
  ConsumerState<_ChangeWorkshopSheet> createState() => _ChangeWorkshopSheetState();
}

class _ChangeWorkshopSheetState extends ConsumerState<_ChangeWorkshopSheet> {
  bool _isLoading = true;
  List<NearbyWorkshop> _workshops = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadWorkshops();
  }

  Future<void> _loadWorkshops() async {
    try {
      final repo = ref.read(workshopRepositoryProvider);
      final workshops = await repo.getNearbyWorkshops(
        widget.incident.latitude!, 
        widget.incident.longitude!,
        radius: 50000 // 50 km para asegurar que salgan todos los talleres de la ciudad
      );
      setState(() {
        _workshops = workshops;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al cargar talleres: $e')));
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateWorkshop(int? workshopId) async {
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(incidentRepositoryProvider);
      await repo.updateIncident(widget.incident.id, {'workshop_id': workshopId ?? -1});
      if (mounted) {
        Navigator.pop(context);
        ref.invalidate(myIncidentsProvider);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Taller actualizado correctamente')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar taller: $e')));
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cambiar Taller Preferencial', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Selecciona el taller al que deseas enviar esta solicitud.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    leading: const Icon(Icons.public, color: Colors.blue),
                    title: const Text('Cualquiera (Todos pueden ver)'),
                    subtitle: const Text('Recomendado para atención rápida'),
                    onTap: _isSaving ? null : () => _updateWorkshop(null),
                  ),
                  const Divider(),
                  ..._workshops.map((w) => ListTile(
                    leading: const Icon(Icons.build_circle, color: Colors.orange),
                    title: Text(w.workshop.name),
                    subtitle: Text('${(w.distanceMeters / 1000).toStringAsFixed(1)} km - ${w.workshop.addressText}'),
                    onTap: _isSaving ? null : () => _updateWorkshop(w.workshop.id),
                  )),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


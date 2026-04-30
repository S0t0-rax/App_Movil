import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/features/incidents/providers/incident_provider.dart';
import 'package:movil_app/data/models/incident_model.dart';
import 'package:intl/intl.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Historial de Servicios',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent),
            ),
          ),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Consulta tus solicitudes finalizadas y detalles técnicos.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ref.watch(myIncidentsProvider).when(
              data: (incidents) {
                final history = incidents.where((i) => 
                  i.status == 'resolved' || 
                  i.status == 'cancelled' || 
                  i.status == 'rejected'
                ).toList();
                
                if (history.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(myIncidentsProvider);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.5,
                        alignment: Alignment.center,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aún no tienes servicios en tu historial.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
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
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final incident = history[index];
                      return _buildHistoryCard(incident);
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

  Widget _buildHistoryCard(IncidentModel incident) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    String duration = 'N/A';
    
    if (incident.finishedAt != null && incident.startedAt != null) {
      final diff = incident.finishedAt!.difference(incident.startedAt!);
      if (diff.inHours > 0) {
        duration = '${diff.inHours}h ${diff.inMinutes % 60}m';
      } else {
        duration = '${diff.inMinutes}m';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Servicio #${incident.id}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                _buildStatusChip(incident.status, incident.statusText),
              ],
            ),
            const Divider(height: 24),
            
            _buildDetailRow(Icons.calendar_today, 'Reportado:', dateFormat.format(incident.reportedAt)),
            if (incident.scheduledAt != null)
              _buildDetailRow(Icons.check_circle_outline, 'Aceptado:', dateFormat.format(incident.scheduledAt!)),
            if (incident.startedAt != null)
              _buildDetailRow(Icons.location_on_outlined, 'Mecánico llegó:', dateFormat.format(incident.startedAt!)),
            if (incident.finishedAt != null)
              _buildDetailRow(Icons.flag_outlined, 'Finalizado:', dateFormat.format(incident.finishedAt!)),
            
            if (incident.workshopName != null)
              _buildDetailRow(Icons.business, 'Taller:', incident.workshopName!),
            if (incident.mechanicName != null)
              _buildDetailRow(Icons.person_outline, 'Técnico:', incident.mechanicName!),
            
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetric('Duración', duration, Icons.timer_outlined),
                  _buildMetric('Costo Final', '\$ --', Icons.payments_outlined),
                ],
              ),
            ),
            
            if (incident.description != null && incident.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Diagnóstico:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                incident.description!,
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status, String text) {
    Color color = Colors.grey;
    if (status == 'resolved') color = Colors.green;
    if (status == 'cancelled' || status == 'rejected') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.blueAccent),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}

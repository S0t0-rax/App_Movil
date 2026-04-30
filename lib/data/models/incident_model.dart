class IncidentModel {
  final int id;
  final int? serviceOrderId;
  final String status;
  final String severityLevel;
  final DateTime reportedAt;
  final String? description;
  final String? addressReference;
  final String? workshopName;
  final String? mechanicName;
  final String? arrivalStatus;
  final DateTime? scheduledAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final double? latitude;
  final double? longitude;

  IncidentModel({
    required this.id,
    this.serviceOrderId,
    required this.status,
    required this.severityLevel,
    required this.reportedAt,
    this.description,
    this.addressReference,
    this.workshopName,
    this.mechanicName,
    this.arrivalStatus,
    this.scheduledAt,
    this.startedAt,
    this.finishedAt,
    this.latitude,
    this.longitude,
  });

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    return IncidentModel(
      id: json['id'],
      serviceOrderId: json['service_order_id'],
      status: json['status'],
      severityLevel: json['severity_level'],
      reportedAt: DateTime.parse(json['reported_at']),
      description: json['description'],
      addressReference: json['address_reference'],
      workshopName: json['workshop_name'],
      mechanicName: json['mechanic_name'],
      arrivalStatus: json['arrival_status'],
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at']) : null,
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at']) : null,
      finishedAt: json['finished_at'] != null ? DateTime.parse(json['finished_at']) : null,
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
    );
  }

  String get statusText {
    switch (status) {
      case 'open': return 'Buscando Taller';
      case 'assigned': return 'Esperando al Mecánico';
      case 'in_progress': return 'En Reparación';
      case 'resolved': return 'Finalizado';
      case 'cancelled': return 'Cancelado';
      case 'rejected': return 'Rechazado';
      default: return status;
    }
  }

  String get arrivalStatusText {
    switch (arrivalStatus) {
      case 'pending': return 'Esperando mecánico...';
      case 'on_the_way': return 'Mecánico en camino';
      case 'arrived': return 'Mecánico llegó al lugar';
      case 'in_workshop': return 'Atención en Taller';
      case 'delayed': return 'Mecánico retrasado';
      default: return 'Mecánico Asignado';
    }
  }
}

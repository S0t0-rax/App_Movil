class WorkshopModel {
  final int id;
  final String name;
  final String addressText;
  final String? taxId;
  final double latitude;
  final double longitude;
  final double? rating;

  WorkshopModel({
    required this.id,
    required this.name,
    required this.addressText,
    this.taxId,
    required this.latitude,
    required this.longitude,
    this.rating,
  });

  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      id: json['id'],
      name: json['name'],
      addressText: json['address_text'],
      taxId: json['tax_id'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
    );
  }
}

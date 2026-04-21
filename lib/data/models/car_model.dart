class CarModel {
  final int id;
  final String licensePlate;
  final String model;
  final String brand;
  final int? year;
  final String? color;

  CarModel({
    required this.id,
    required this.licensePlate,
    required this.model,
    required this.brand,
    this.year,
    this.color,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'],
      licensePlate: json['license_plate'],
      model: json['model'],
      brand: json['brand'],
      year: json['year'],
      color: json['color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'license_plate': licensePlate,
      'model': model,
      'brand': brand,
      'year': year,
      'color': color,
    };
  }
}

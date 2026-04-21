class UserModel {
  final int id;
  final String email;
  final String fullName;
  final String? phone;
  final List<String> roles;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      phone: json['phone'],
      roles: List<String>.from(json['roles']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'roles': roles,
    };
  }
}

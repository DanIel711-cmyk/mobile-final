class UserModel {
  final int id;
  final String name;
  final String email;
  final String? contactNumber;
  final String? address;
  final String? zone;
  final int? bhwId;
  final bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.contactNumber,
    this.address,
    this.zone,
    this.bhwId,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      contactNumber: json['contact_number'],
      address: json['address'],
      zone: json['zone'],
      bhwId: json['bhw_id'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'contact_number': contactNumber,
      'address': address,
      'zone': zone,
      'bhw_id': bhwId,
      'is_active': isActive,
    };
  }
}

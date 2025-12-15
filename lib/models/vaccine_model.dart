class VaccineModel {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  VaccineModel({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory VaccineModel.fromJson(Map<String, dynamic> json) {
    return VaccineModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      isActive: json['is_active'] ?? true,
    );
  }
}

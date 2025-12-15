class BhwModel {
  final int id;
  final String name;
  final String email;
  final String? contactNumber;
  final String? assignedZone;

  BhwModel({
    required this.id,
    required this.name,
    required this.email,
    this.contactNumber,
    this.assignedZone,
  });

  factory BhwModel.fromJson(Map<String, dynamic> json) {
    return BhwModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      contactNumber: json['contact_number'],
      assignedZone: json['assigned_zone'],
    );
  }
}

import 'bhw_model.dart';
import 'growth_record_model.dart';
import 'vaccination_schedule_model.dart';

class ChildModel {
  final int id;
  final int parentId;
  final String name;
  final String gender;
  final DateTime birthdate;
  final String? placeOfBirth;
  final double? birthWeight;
  final double? birthHeight;
  final String zone;
  final int? bhwId;
  final bool isActive;
  final BhwModel? bhw;
  final List<VaccinationScheduleModel>? vaccinationSchedules;
  final List<GrowthRecordModel>? growthRecords;

  ChildModel({
    required this.id,
    required this.parentId,
    required this.name,
    required this.gender,
    required this.birthdate,
    this.placeOfBirth,
    this.birthWeight,
    this.birthHeight,
    required this.zone,
    this.bhwId,
    required this.isActive,
    this.bhw,
    this.vaccinationSchedules,
    this.growthRecords,
  });

  int get ageInMonths {
    final now = DateTime.now();
    return (now.year - birthdate.year) * 12 + (now.month - birthdate.month);
  }

  String get ageDisplay {
    final months = ageInMonths;
    if (months < 12) {
      return '$months ${months == 1 ? "month" : "months"}';
    }
    final years = months ~/ 12;
    final remainingMonths = months % 12;
    if (remainingMonths == 0) {
      return '$years ${years == 1 ? "year" : "years"}';
    }
    return '$years ${years == 1 ? "year" : "years"}, $remainingMonths ${remainingMonths == 1 ? "month" : "months"}';
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'],
      parentId: json['parent_id'],
      name: json['name'],
      gender: json['gender'],
      birthdate: DateTime.parse(json['birthdate']),
      placeOfBirth: json['place_of_birth'],
      birthWeight: json['birth_weight'] != null ? double.parse(json['birth_weight'].toString()) : null,
      birthHeight: json['birth_height'] != null ? double.parse(json['birth_height'].toString()) : null,
      zone: json['zone'],
      bhwId: json['bhw_id'],
      isActive: json['is_active'] ?? true,
      bhw: json['bhw'] != null ? BhwModel.fromJson(json['bhw']) : null,
      vaccinationSchedules: json['vaccination_schedules'] != null
          ? (json['vaccination_schedules'] as List)
              .map((e) => VaccinationScheduleModel.fromJson(e))
              .toList()
          : null,
      growthRecords: json['growth_records'] != null
          ? (json['growth_records'] as List)
              .map((e) => GrowthRecordModel.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'name': name,
      'gender': gender,
      'birthdate': birthdate.toIso8601String(),
      'place_of_birth': placeOfBirth,
      'birth_weight': birthWeight,
      'birth_height': birthHeight,
      'zone': zone,
      'bhw_id': bhwId,
      'is_active': isActive,
    };
  }
}

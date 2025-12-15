import 'bhw_model.dart';
import 'vaccine_model.dart';

class VaccinationScheduleModel {
  final int id;
  final int childId;
  final int vaccineId;
  final DateTime scheduledDate;
  final int ageInMonths;
  final String status; 
  final DateTime? vaccinationDate;
  final int? administeredBy;
  final String? notes;
  final VaccineModel? vaccine;
  final BhwModel? administrator;

  VaccinationScheduleModel({
    required this.id,
    required this.childId,
    required this.vaccineId,
    required this.scheduledDate,
    required this.ageInMonths,
    required this.status,
    this.vaccinationDate,
    this.administeredBy,
    this.notes,
    this.vaccine,
    this.administrator,
  });

  bool get isPending => status == 'pending';
  bool get isCompleted => status == 'completed';
  bool get isMissed => status == 'missed';
  bool get isUpcoming => isPending && scheduledDate.isAfter(DateTime.now());
  bool get isOverdue => isPending && scheduledDate.isBefore(DateTime.now());

  int get daysUntilDue {
    return scheduledDate.difference(DateTime.now()).inDays;
  }

  factory VaccinationScheduleModel.fromJson(Map<String, dynamic> json) {
    return VaccinationScheduleModel(
      id: json['id'],
      childId: json['child_id'],
      vaccineId: json['vaccine_id'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      ageInMonths: json['age_in_months'],
      status: json['status'],
      vaccinationDate: json['vaccination_date'] != null 
          ? DateTime.parse(json['vaccination_date']) 
          : null,
      administeredBy: json['administered_by'],
      notes: json['notes'],
      vaccine: json['vaccine'] != null 
          ? VaccineModel.fromJson(json['vaccine']) 
          : null,
      administrator: json['administrator'] != null 
          ? BhwModel.fromJson(json['administrator']) 
          : null,
    );
  }
}
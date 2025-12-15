import 'bhw_model.dart';

class GrowthRecordModel {
  final int id;
  final int childId;
  final DateTime measurementDate;
  final double? weight;
  final double? height;
  final int recordedBy;
  final String? notes;
  final BhwModel? recorder;

  GrowthRecordModel({
    required this.id,
    required this.childId,
    required this.measurementDate,
    this.weight,
    this.height,
    required this.recordedBy,
    this.notes,
    this.recorder,
  });

  factory GrowthRecordModel.fromJson(Map<String, dynamic> json) {
    return GrowthRecordModel(
      id: json['id'],
      childId: json['child_id'],
      measurementDate: DateTime.parse(json['measurement_date']),
      weight: json['weight'] != null ? double.parse(json['weight'].toString()) : null,
      height: json['height'] != null ? double.parse(json['height'].toString()) : null,
      recordedBy: json['recorded_by'],
      notes: json['notes'],
      recorder: json['recorder'] != null 
          ? BhwModel.fromJson(json['recorder']) 
          : null,
    );
  }
}

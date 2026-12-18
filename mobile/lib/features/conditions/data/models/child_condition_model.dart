import '../../../children/data/models/child_model.dart';

class ChildConditionModel {
  const ChildConditionModel({
    required this.id,
    required this.childId,
    required this.recordedDate,
    required this.healthStatus,
    this.breakfast,
    this.bowelMovement,
    this.milkIntake,
    this.privateNotes,
    this.child,
  });

  final int id;
  final int childId;
  final String recordedDate;
  final String healthStatus;
  final String? breakfast;
  final String? bowelMovement;
  final String? milkIntake;
  final String? privateNotes;
  final ChildModel? child;

  factory ChildConditionModel.fromJson(Map<String, dynamic> json) {
    return ChildConditionModel(
      id: (json['id'] as num).toInt(),
      childId: (json['child_id'] as num).toInt(),
      recordedDate: (json['recorded_date'] as String?) ?? '',
      healthStatus: (json['health_status'] as String?) ?? '',
      breakfast: json['breakfast'] as String?,
      bowelMovement: json['bowel_movement'] as String?,
      milkIntake: json['milk_intake'] as String?,
      privateNotes: json['private_notes'] as String?,
      child: json['child'] is Map<String, dynamic>
          ? ChildModel.fromJson(json['child'] as Map<String, dynamic>)
          : null,
    );
  }
}

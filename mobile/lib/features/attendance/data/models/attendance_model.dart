import '../../../children/data/models/child_model.dart';

class AttendanceModel {
  const AttendanceModel({
    required this.id,
    required this.childId,
    required this.attendanceDate,
    required this.checkInAt,
    required this.isLatePickup,
    required this.lateMinutes,
    this.checkOutAt,
    this.pickedUpBy,
    this.notes,
    this.child,
  });

  final int id;
  final int childId;
  final String attendanceDate;
  final String checkInAt;
  final bool isLatePickup;
  final int lateMinutes;
  final String? checkOutAt;
  final String? pickedUpBy;
  final String? notes;
  final ChildModel? child;

  bool get isCheckedOut => checkOutAt != null && checkOutAt!.isNotEmpty;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: (json['id'] as num).toInt(),
      childId: (json['child_id'] as num).toInt(),
      attendanceDate: (json['attendance_date'] as String?) ?? '',
      checkInAt: (json['check_in_at'] as String?) ?? '',
      isLatePickup: (json['is_late_pickup'] as bool?) ?? false,
      lateMinutes: (json['late_minutes'] as num?)?.toInt() ?? 0,
      checkOutAt: json['check_out_at'] as String?,
      pickedUpBy: json['picked_up_by'] as String?,
      notes: json['notes'] as String?,
      child: json['child'] is Map<String, dynamic>
          ? ChildModel.fromJson(json['child'] as Map<String, dynamic>)
          : null,
    );
  }
}

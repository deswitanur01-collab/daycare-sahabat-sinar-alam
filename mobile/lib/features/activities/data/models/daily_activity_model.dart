import '../../../children/data/models/child_model.dart';

class DailyActivityModel {
  const DailyActivityModel({
    required this.id,
    required this.activityDate,
    required this.activityTime,
    required this.category,
    required this.title,
    required this.isShared,
    this.childId,
    this.description,
    this.child,
  });

  final int id;
  final int? childId;
  final String activityDate;
  final String activityTime;
  final String category;
  final String title;
  final String? description;
  final bool isShared;
  final ChildModel? child;

  factory DailyActivityModel.fromJson(Map<String, dynamic> json) {
    return DailyActivityModel(
      id: (json['id'] as num).toInt(),
      childId: (json['child_id'] as num?)?.toInt(),
      activityDate: (json['activity_date'] as String?) ?? '',
      activityTime: (json['activity_time'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      isShared: (json['is_shared'] as bool?) ?? false,
      child: json['child'] is Map<String, dynamic>
          ? ChildModel.fromJson(json['child'] as Map<String, dynamic>)
          : null,
    );
  }
}

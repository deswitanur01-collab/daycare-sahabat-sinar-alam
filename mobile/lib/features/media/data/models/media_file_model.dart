import '../../../children/data/models/child_model.dart';

class MediaFileModel {
  const MediaFileModel({
    required this.id,
    required this.mediaType,
    required this.mimeType,
    required this.fileSize,
    required this.capturedDate,
    required this.streamUrl,
    this.childId,
    this.activityId,
    this.caption,
    this.child,
  });

  final int id;
  final int? childId;
  final int? activityId;
  final String mediaType;
  final String mimeType;
  final int fileSize;
  final String capturedDate;
  final String streamUrl;
  final String? caption;
  final ChildModel? child;

  bool get isImage => mediaType == 'image';

  factory MediaFileModel.fromJson(Map<String, dynamic> json) {
    return MediaFileModel(
      id: (json['id'] as num).toInt(),
      childId: (json['child_id'] as num?)?.toInt(),
      activityId: (json['activity_id'] as num?)?.toInt(),
      mediaType: (json['media_type'] as String?) ?? 'image',
      mimeType: (json['mime_type'] as String?) ?? '',
      fileSize: (json['file_size'] as num?)?.toInt() ?? 0,
      capturedDate: (json['captured_date'] as String?) ?? '',
      streamUrl: (json['stream_url'] as String?) ?? '',
      caption: json['caption'] as String?,
      child: json['child'] is Map<String, dynamic>
          ? ChildModel.fromJson(json['child'] as Map<String, dynamic>)
          : null,
    );
  }
}

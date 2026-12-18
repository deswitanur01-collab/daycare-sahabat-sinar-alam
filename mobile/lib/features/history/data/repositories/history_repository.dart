import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../activities/data/models/daily_activity_model.dart';
import '../../../attendance/data/models/attendance_model.dart';
import '../../../children/data/models/child_model.dart';
import '../../../conditions/data/models/child_condition_model.dart';
import '../../../media/data/models/media_file_model.dart';

class ChildHistoryModel {
  const ChildHistoryModel({
    required this.child,
    required this.startDate,
    required this.endDate,
    required this.attendances,
    required this.activities,
    required this.conditions,
    required this.media,
  });

  final ChildModel child;
  final String startDate;
  final String endDate;
  final List<AttendanceModel> attendances;
  final List<DailyActivityModel> activities;
  final List<ChildConditionModel> conditions;
  final List<MediaFileModel> media;

  factory ChildHistoryModel.fromJson(Map<String, dynamic> json) {
    final period = (json['period'] as Map<String, dynamic>?) ?? {};
    return ChildHistoryModel(
      child: ChildModel.fromJson(json['child'] as Map<String, dynamic>),
      startDate: (period['start_date'] as String?) ?? '',
      endDate: (period['end_date'] as String?) ?? '',
      attendances: ((json['attendances'] as List<dynamic>?) ?? [])
          .map((e) => AttendanceModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      activities: ((json['activities'] as List<dynamic>?) ?? [])
          .map((e) => DailyActivityModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      conditions: ((json['conditions'] as List<dynamic>?) ?? [])
          .map((e) => ChildConditionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      media: ((json['media'] as List<dynamic>?) ?? [])
          .map((e) => MediaFileModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HistoryRepository {
  HistoryRepository(this._dio);

  final Dio _dio;

  Future<ChildHistoryModel> getChildHistory({
    required int childId,
    required String period,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.children}/$childId/history',
        queryParameters: {'period': period},
      );
      return ChildHistoryModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.watch(dioClientProvider));
});

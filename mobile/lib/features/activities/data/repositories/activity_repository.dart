import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/daily_activity_model.dart';

class ActivityRepository {
  ActivityRepository(this._dio);

  final Dio _dio;

  Future<List<DailyActivityModel>> getActivities({String? date}) async {
    try {
      final response = await _dio.get(
        AppConstants.activities,
        queryParameters: {
          if (date != null && date.isNotEmpty) 'date': date,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((e) => DailyActivityModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DailyActivityModel> createActivity({
    int? childId,
    required String activityDate,
    required String activityTime,
    required String category,
    required String title,
    String? description,
    bool isShared = false,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.activities,
        data: {
          if (!isShared && childId != null) 'child_id': childId,
          'activity_date': activityDate,
          'activity_time': activityTime,
          'category': category.trim(),
          'title': title.trim(),
          if (description != null && description.trim().isNotEmpty)
            'description': description.trim(),
          'is_shared': isShared,
        },
      );
      return DailyActivityModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteActivity(int id) async {
    try {
      await _dio.delete('${AppConstants.activities}/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(ref.watch(dioClientProvider));
});

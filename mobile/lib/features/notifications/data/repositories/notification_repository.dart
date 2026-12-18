import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  NotificationRepository(this._dio);

  final Dio _dio;

  Future<NotificationListResponse> getNotifications() async {
    try {
      final response = await _dio.get(
        AppConstants.notifications,
        queryParameters: {'per_page': 50},
      );
      final rawList = (response.data['data'] as List<dynamic>?) ?? [];
      final unreadCount =
          (response.data['unread_count'] as num?)?.toInt() ?? 0;
      return NotificationListResponse(
        items: rawList
            .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        unreadCount: unreadCount,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _dio.patch('${AppConstants.notifications}/$id/read');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _dio.patch('${AppConstants.notifications}/read-all');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<int> broadcastAnnouncement({
    required String title,
    required String message,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.notifications}/broadcast',
        data: {
          'title': title,
          'message': message,
        },
      );
      final data = response.data['data'] as Map<String, dynamic>?;
      return (data?['sent_count'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(dioClientProvider));
});

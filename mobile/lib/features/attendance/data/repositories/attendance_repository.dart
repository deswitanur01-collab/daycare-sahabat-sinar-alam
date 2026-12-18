import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/attendance_model.dart';

class AttendanceRepository {
  AttendanceRepository(this._dio);

  final Dio _dio;

  Future<List<AttendanceModel>> getAttendances({String? date}) async {
    try {
      final response = await _dio.get(
        AppConstants.attendances,
        queryParameters: {
          if (date != null && date.isNotEmpty) 'date': date,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => AttendanceModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AttendanceModel> checkIn({
    required int childId,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.attendances}/check-in',
        data: {
          'child_id': childId,
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      return AttendanceModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<AttendanceModel> checkOut({
    required int attendanceId,
    String? pickedUpBy,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.attendances}/$attendanceId/check-out',
        data: {
          if (pickedUpBy != null && pickedUpBy.trim().isNotEmpty)
            'picked_up_by': pickedUpBy.trim(),
          if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        },
      );
      return AttendanceModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepository(ref.watch(dioClientProvider));
});

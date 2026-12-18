import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/child_condition_model.dart';

class ConditionRepository {
  ConditionRepository(this._dio);

  final Dio _dio;

  Future<List<ChildConditionModel>> getConditions({String? date}) async {
    try {
      final response = await _dio.get(
        AppConstants.conditions,
        queryParameters: {
          if (date != null && date.isNotEmpty) 'date': date,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((e) => ChildConditionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildConditionModel> createCondition({
    required int childId,
    required String recordedDate,
    required String healthStatus,
    String? breakfast,
    String? bowelMovement,
    String? milkIntake,
    String? privateNotes,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.conditions,
        data: {
          'child_id': childId,
          'recorded_date': recordedDate,
          'health_status': healthStatus.trim(),
          if (breakfast != null && breakfast.trim().isNotEmpty)
            'breakfast': breakfast.trim(),
          if (bowelMovement != null && bowelMovement.trim().isNotEmpty)
            'bowel_movement': bowelMovement.trim(),
          if (milkIntake != null && milkIntake.trim().isNotEmpty)
            'milk_intake': milkIntake.trim(),
          if (privateNotes != null && privateNotes.trim().isNotEmpty)
            'private_notes': privateNotes.trim(),
        },
      );
      return ChildConditionModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteCondition(int id) async {
    try {
      await _dio.delete('${AppConstants.conditions}/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final conditionRepositoryProvider = Provider<ConditionRepository>((ref) {
  return ConditionRepository(ref.watch(dioClientProvider));
});

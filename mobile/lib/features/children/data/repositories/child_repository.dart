import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/child_model.dart';

class ChildRepository {
  ChildRepository(this._dio);

  final Dio _dio;

  Future<List<ChildModel>> getChildren({String? query, String? status}) async {
    try {
      final response = await _dio.get(
        AppConstants.children,
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (status != null && status.isNotEmpty) 'status': status,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => ChildModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildModel> getChildDetail(int id) async {
    try {
      final response = await _dio.get('${AppConstants.children}/$id');
      return ChildModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildModel> updateChild(int id, Map<String, dynamic> payload) async {
    try {
      final response =
          await _dio.put('${AppConstants.children}/$id', data: payload);
      return ChildModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<ParentSummaryModel>> getParents({String? query}) async {
    try {
      final response = await _dio.get(
        AppConstants.parents,
        queryParameters: {
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) =>
              ParentSummaryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final childRepositoryProvider = Provider<ChildRepository>((ref) {
  return ChildRepository(ref.watch(dioClientProvider));
});

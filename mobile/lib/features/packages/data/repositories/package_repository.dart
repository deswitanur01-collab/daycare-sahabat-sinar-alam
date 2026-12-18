import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/package_model.dart';

class PackageRepository {
  PackageRepository(this._dio);

  final Dio _dio;

  Future<List<PackageModel>> getPackages({bool? isActive}) async {
    try {
      final response = await _dio.get(
        AppConstants.packages,
        queryParameters: {
          if (isActive != null) 'is_active': isActive,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => PackageModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PackageModel> createPackage({
    required String name,
    required String ageGroup,
    required String durationType,
    required double price,
    int? minAgeMonths,
    int? maxAgeMonths,
    String? description,
    bool isActive = true,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.packages,
        data: {
          'name': name,
          'age_group': ageGroup,
          'duration_type': durationType,
          'price': price,
          if (minAgeMonths != null) 'min_age_months': minAgeMonths,
          if (maxAgeMonths != null) 'max_age_months': maxAgeMonths,
          if (description != null && description.isNotEmpty)
            'description': description,
          'is_active': isActive,
        },
      );
      return PackageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PackageModel> updatePackage(
    int id, {
    required String name,
    required String ageGroup,
    required String durationType,
    required double price,
    int? minAgeMonths,
    int? maxAgeMonths,
    String? description,
    required bool isActive,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.packages}/$id',
        data: {
          'name': name,
          'age_group': ageGroup,
          'duration_type': durationType,
          'price': price,
          'min_age_months': minAgeMonths,
          'max_age_months': maxAgeMonths,
          'description': description,
          'is_active': isActive,
        },
      );
      return PackageModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deletePackage(int id) async {
    try {
      await _dio.delete('${AppConstants.packages}/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final packageRepositoryProvider = Provider<PackageRepository>((ref) {
  return PackageRepository(ref.watch(dioClientProvider));
});

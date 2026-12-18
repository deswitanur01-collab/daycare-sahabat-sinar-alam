import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dashboard_model.dart';

class DashboardRepository {
  DashboardRepository(this._dio);

  final Dio _dio;

  Future<ParentDashboardModel> getParentDashboard() async {
    try {
      final response = await _dio.get(AppConstants.dashboard);
      return ParentDashboardModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<CaregiverDashboardModel> getCaregiverDashboard() async {
    try {
      final response = await _dio.get(AppConstants.dashboard);
      return CaregiverDashboardModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepository(ref.watch(dioClientProvider));
});

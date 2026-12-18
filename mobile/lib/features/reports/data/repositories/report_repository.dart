import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/development_report_model.dart';

class ReportRepository {
  ReportRepository(this._dio);

  final Dio _dio;

  Future<List<DevelopmentReportModel>> getReports({
    String? status,
    int? childId,
    String? semester,
  }) async {
    try {
      final response = await _dio.get(
        AppConstants.reports,
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          if (childId != null) 'child_id': childId,
          if (semester != null && semester.isNotEmpty) 'semester': semester,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map(
            (e) => DevelopmentReportModel.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DevelopmentReportModel> getReportDetail(int id) async {
    try {
      final response = await _dio.get('${AppConstants.reports}/$id');
      return DevelopmentReportModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DevelopmentReportModel> createReport({
    required int childId,
    required String semester,
    required String academicYear,
    int? ageInMonths,
    String? fineMotorNotes,
    String? grossMotorNotes,
    String? languageSpeechNotes,
    String? socialIndependenceNotes,
    String? conclusion,
    String? recommendation,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.reports,
        data: {
          'child_id': childId,
          'semester': semester,
          'academic_year': academicYear,
          'age_in_months': ?ageInMonths,
          'fine_motor_notes': fineMotorNotes,
          'gross_motor_notes': grossMotorNotes,
          'language_speech_notes': languageSpeechNotes,
          'social_independence_notes': socialIndependenceNotes,
          'conclusion': conclusion,
          'recommendation': recommendation,
        },
      );
      return DevelopmentReportModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DevelopmentReportModel> updateReport(
    int id, {
    int? ageInMonths,
    String? fineMotorNotes,
    String? grossMotorNotes,
    String? languageSpeechNotes,
    String? socialIndependenceNotes,
    String? conclusion,
    String? recommendation,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.reports}/$id',
        data: {
          'age_in_months': ?ageInMonths,
          'fine_motor_notes': fineMotorNotes,
          'gross_motor_notes': grossMotorNotes,
          'language_speech_notes': languageSpeechNotes,
          'social_independence_notes': socialIndependenceNotes,
          'conclusion': conclusion,
          'recommendation': recommendation,
        },
      );
      return DevelopmentReportModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<DevelopmentReportModel> publishReport(int id) async {
    try {
      final response = await _dio.patch('${AppConstants.reports}/$id/publish');
      return DevelopmentReportModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.watch(dioClientProvider));
});

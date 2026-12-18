import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/child_registration_model.dart';

class RegistrationRepository {
  RegistrationRepository(this._dio);

  final Dio _dio;

  Future<List<ChildRegistrationModel>> getRegistrations({String? status}) async {
    try {
      final response = await _dio.get(
        AppConstants.registrations,
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) =>
              ChildRegistrationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildRegistrationModel> getRegistrationDetail(int id) async {
    try {
      final response = await _dio.get('${AppConstants.registrations}/$id');
      return ChildRegistrationModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildRegistrationModel> submitRegistration({
    required int packageId,
    required String childName,
    required String gender,
    required String birthDate,
    required String kkFilePath,
    required String birthCertFilePath,
    String? nickname,
    String? birthPlace,
    String? allergies,
    String? specialNotes,
  }) async {
    try {
      final formData = FormData.fromMap({
        'package_id': packageId,
        'child_name': childName.trim(),
        if (nickname != null && nickname.trim().isNotEmpty)
          'nickname': nickname.trim(),
        'gender': gender,
        if (birthPlace != null && birthPlace.trim().isNotEmpty)
          'birth_place': birthPlace.trim(),
        'birth_date': birthDate,
        if (allergies != null && allergies.trim().isNotEmpty)
          'allergies': allergies.trim(),
        if (specialNotes != null && specialNotes.trim().isNotEmpty)
          'special_notes': specialNotes.trim(),
        'kk_document': await MultipartFile.fromFile(kkFilePath),
        'birth_certificate': await MultipartFile.fromFile(birthCertFilePath),
      });

      final response =
          await _dio.post(AppConstants.registrations, data: formData);
      return ChildRegistrationModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildRegistrationModel> resubmitRegistration({
    required int id,
    required int packageId,
    required String childName,
    required String gender,
    required String birthDate,
    String? kkFilePath,
    String? birthCertFilePath,
    String? nickname,
    String? birthPlace,
    String? allergies,
    String? specialNotes,
  }) async {
    try {
      final formData = FormData.fromMap({
        '_method': 'PUT',
        'package_id': packageId,
        'child_name': childName.trim(),
        if (nickname != null && nickname.trim().isNotEmpty)
          'nickname': nickname.trim(),
        'gender': gender,
        if (birthPlace != null && birthPlace.trim().isNotEmpty)
          'birth_place': birthPlace.trim(),
        'birth_date': birthDate,
        if (allergies != null && allergies.trim().isNotEmpty)
          'allergies': allergies.trim(),
        if (specialNotes != null && specialNotes.trim().isNotEmpty)
          'special_notes': specialNotes.trim(),
        if (kkFilePath != null)
          'kk_document': await MultipartFile.fromFile(kkFilePath),
        if (birthCertFilePath != null)
          'birth_certificate': await MultipartFile.fromFile(birthCertFilePath),
      });

      final response =
          await _dio.post('${AppConstants.registrations}/$id', data: formData);
      return ChildRegistrationModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<ChildRegistrationModel> verifyRegistration({
    required int id,
    required String status,
    String? rejectionReason,
  }) async {
    try {
      final response = await _dio.patch(
        '${AppConstants.registrations}/$id/verify',
        data: {
          'status': status,
          if (rejectionReason != null && rejectionReason.trim().isNotEmpty)
            'rejection_reason': rejectionReason.trim(),
        },
      );
      return ChildRegistrationModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final registrationRepositoryProvider = Provider<RegistrationRepository>((ref) {
  return RegistrationRepository(ref.watch(dioClientProvider));
});

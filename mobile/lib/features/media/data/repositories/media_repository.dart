import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/media_file_model.dart';

class MediaRepository {
  MediaRepository(this._dio);

  final Dio _dio;

  Future<List<MediaFileModel>> getMedia({String? date}) async {
    try {
      final response = await _dio.get(
        AppConstants.media,
        queryParameters: {
          if (date != null && date.isNotEmpty) 'date': date,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((e) => MediaFileModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<MediaFileModel> uploadMedia({
    int? childId,
    required String filePath,
    String? caption,
    String? capturedDate,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (childId != null) 'child_id': childId,
        if (caption != null && caption.trim().isNotEmpty)
          'caption': caption.trim(),
        if (capturedDate != null && capturedDate.isNotEmpty)
          'captured_date': capturedDate,
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(AppConstants.media, data: formData);
      return MediaFileModel.fromJson(
          response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> deleteMedia(int id) async {
    try {
      await _dio.delete('${AppConstants.media}/$id');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepository(ref.watch(dioClientProvider));
});

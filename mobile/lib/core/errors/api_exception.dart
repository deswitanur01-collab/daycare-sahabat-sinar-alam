import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;

  factory ApiException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;

    if (response?.data is Map<String, dynamic>) {
      final data = response!.data as Map<String, dynamic>;
      final message = (data['message'] as String?) ?? 'Terjadi kesalahan pada server.';
      final rawErrors = data['errors'];
      final parsedErrors = <String, List<String>>{};

      if (rawErrors is Map<String, dynamic>) {
        for (final entry in rawErrors.entries) {
          if (entry.value is List) {
            parsedErrors[entry.key] = (entry.value as List)
                .map((e) => e.toString())
                .toList();
          }
        }
      }

      return ApiException(
        message: message,
        statusCode: statusCode,
        fieldErrors: parsedErrors,
      );
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Koneksi ke server habis waktu. Periksa jaringan Anda.',
        statusCode: statusCode,
      );
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Tidak dapat terhubung ke server.',
        statusCode: statusCode,
      );
    }

    return ApiException(
      message: 'Terjadi gangguan jaringan.',
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}

import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiException.fromDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        return ApiException(
          message: (errObj['message'] as String?) ?? AppStrings.unexpectedError,
          statusCode: statusCode,
          code: errObj['code'] as String?,
        );
      }
    }
    if (statusCode == 401) {
      return const ApiException(
        message: AppStrings.sessionExpired,
        statusCode: 401,
        code: 'UNAUTHORIZED',
      );
    }
    return ApiException(
      message: error.message ?? AppStrings.unexpectedError,
      statusCode: statusCode,
    );
  }

  @override
  String toString() => message;
}

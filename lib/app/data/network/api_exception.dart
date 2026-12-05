import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  factory ApiException.fromDio(DioException error) {
    final data = error.response?.data;
    String? message;
    String? code;

    if (data is Map<String, dynamic>) {
      message = data['message']?.toString();
      code = data['code']?.toString();
    }

    return ApiException(
      message:
          message ?? error.message ?? 'Something went wrong. Please try again.',
      statusCode: error.response?.statusCode,
      code: code,
    );
  }

  @override
  String toString() => message;
}

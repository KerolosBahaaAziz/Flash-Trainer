import 'package:dio/dio.dart';

class ApiErrorDetail {
  const ApiErrorDetail({this.field, this.code, this.message});
  final String? field;
  final String? code;
  final String? message;
  factory ApiErrorDetail.fromJson(Map<String, dynamic> json) => ApiErrorDetail(
        field: json['field']?.toString(),
        code: json['code']?.toString(),
        message: json['message']?.toString(),
      );
}

class ApiException implements Exception {
  const ApiException(
      {required this.message,
      this.statusCode,
      this.code,
      this.details = const [],
      this.requestId});
  final String message;
  final int? statusCode;
  final String? code;
  final List<ApiErrorDetail> details;
  final String? requestId;

  factory ApiException.fromDio(DioException exception) {
    final data = exception.response?.data;
    if (data is Map<String, dynamic>) {
      return ApiException.fromJson(data,
          fallbackStatusCode: exception.response?.statusCode,
          fallbackMessage: exception.message);
    }
    return ApiException(
        message: _describe(exception),
        statusCode: exception.response?.statusCode);
  }

  /// A readable reason for a failure that has no JSON error body, e.g. the
  /// server was unreachable or the request timed out.
  static String _describe(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'The server took too long to respond. Please try again.';
      case DioExceptionType.connectionError:
        return "Can't reach the server. Check your connection and that the "
            'backend is running.';
      case DioExceptionType.badCertificate:
        return 'Secure connection to the server failed.';
      case DioExceptionType.badResponse:
        return 'Server error (${exception.response?.statusCode}). '
            'Please try again.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
        return exception.message ??
            exception.error?.toString() ??
            'Something went wrong. Please try again.';
    }
  }

  factory ApiException.fromJson(Map<String, dynamic> json,
      {int? fallbackStatusCode, String? fallbackMessage}) {
    final rawError = json['error'];
    final error =
        rawError is Map<String, dynamic> ? rawError : <String, dynamic>{};
    final rawMeta = json['meta'];
    final meta =
        rawMeta is Map<String, dynamic> ? rawMeta : <String, dynamic>{};
    final rawDetails = error['details'];
    return ApiException(
      message: error['message']?.toString() ??
          json['message']?.toString() ??
          fallbackMessage ??
          'Something went wrong. Please try again.',
      statusCode: (error['statusCode'] as num?)?.toInt() ?? fallbackStatusCode,
      code: error['code']?.toString(),
      details: rawDetails is List
          ? rawDetails
              .whereType<Map<String, dynamic>>()
              .map(ApiErrorDetail.fromJson)
              .toList()
          : const [],
      requestId: meta['requestId']?.toString(),
    );
  }

  /// The message plus each invalid field the backend reported, so a
  /// `VALIDATION_FAILED` toast says which field is wrong and why.
  @override
  String toString() {
    final lines = details
        .map((d) => d.message ?? d.code)
        .whereType<String>()
        .where((m) => m.isNotEmpty);
    return lines.isEmpty ? message : '$message\n${lines.join('\n')}';
  }
}

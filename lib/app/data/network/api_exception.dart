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
        message: exception.message ?? 'Something went wrong. Please try again.',
        statusCode: exception.response?.statusCode);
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
  @override
  String toString() => message;
}

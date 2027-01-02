import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_endpoints.dart';
import 'api_log_interceptor.dart';

class DioClient {
  /// [interceptors] run after the debug logger, e.g. session renewal.
  DioClient({List<Interceptor> interceptors = const []})
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiEndpoints.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    if (kDebugMode) dio.interceptors.add(ApiLogInterceptor());
    dio.interceptors.addAll(interceptors);
  }

  final Dio dio;
}

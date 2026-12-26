import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only HTTP logger. Prints every request, response and error to the
/// `flutter run` console (and the IDE debug console) with the `[API]` prefix.
///
/// Secrets are never printed (constitution IV): password and token fields in
/// bodies and the Authorization header are replaced with `***`.
class ApiLogInterceptor extends Interceptor {
  static const _redactedKeys = {
    'password',
    'passwordConfirmation',
    'currentPassword',
    'newPassword',
    'newPasswordConfirmation',
    'accessToken',
    'refreshToken',
    'token',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final headers = Map<String, dynamic>.from(options.headers);
    if (headers.containsKey('Authorization')) headers['Authorization'] = '***';
    _log('--> ${options.method} ${options.uri}\n'
        'headers: $headers\n'
        'body: ${_format(options.data)}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log('<-- ${response.statusCode} ${response.requestOptions.method} '
        '${response.requestOptions.uri}\n'
        'body: ${_format(response.data)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    _log('<-- ERROR ${err.requestOptions.method} ${err.requestOptions.uri}\n'
        'type: ${err.type.name}\n'
        'status: ${response?.statusCode}\n'
        'message: ${err.message}\n'
        'cause: ${err.error}\n'
        'body: ${_format(response?.data)}');
    handler.next(err);
  }

  void _log(String message) {
    // debugPrint splits long lines so Android's logcat doesn't truncate them.
    for (final line in message.split('\n')) {
      debugPrint('[API] $line');
    }
  }

  String _format(dynamic data) {
    if (data == null) return '-';
    try {
      return const JsonEncoder.withIndent('  ').convert(_redact(data));
    } catch (_) {
      return data.toString();
    }
  }

  dynamic _redact(dynamic data) {
    if (data is Map) {
      return {
        for (final entry in data.entries)
          entry.key:
              _redactedKeys.contains(entry.key) ? '***' : _redact(entry.value),
      };
    }
    if (data is List) return data.map(_redact).toList();
    return data;
  }
}

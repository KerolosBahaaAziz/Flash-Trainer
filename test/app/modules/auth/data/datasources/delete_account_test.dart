import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/network/dio_client.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the request and answers with [status] and [body].
class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    request = options;
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  AuthRemoteDataSource dataSource(RecordingAdapter adapter) {
    final client = DioClient()..dio.httpClientAdapter = adapter;
    return AuthRemoteDataSource(client: client);
  }

  test('deletes with DELETE /users/me, the password and the token', () async {
    final adapter = RecordingAdapter(200, {'success': true, 'data': null});

    final response = await dataSource(adapter)
        .deleteAccount('s3cretPass', accessToken: 'tok');

    expect(response.success, isTrue);
    expect(adapter.request!.method, 'DELETE');
    expect(adapter.request!.path, 'api/v1/users/me');
    expect(adapter.request!.data, {'password': 's3cretPass'});
    expect(adapter.request!.headers['Authorization'], 'Bearer tok');
  });

  test('a wrong password is reported, not treated as success', () async {
    final adapter = RecordingAdapter(403, {
      'success': false,
      'error': {
        'statusCode': 403,
        'code': 'AUTH_CURRENT_PASSWORD_INCORRECT',
        'message': 'Current password is incorrect.',
      },
    });

    expect(
      () => dataSource(adapter).deleteAccount('wrong', accessToken: 'tok'),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'AUTH_CURRENT_PASSWORD_INCORRECT')),
    );
  });
}

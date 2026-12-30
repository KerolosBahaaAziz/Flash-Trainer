import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flash_trainer_app_bloc/app/data/network/api_endpoints.dart';
import 'package:flash_trainer_app_bloc/app/data/network/auth_session_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../modules/auth/fakes.dart';

/// A fake server: answers by path and by the token in the request.
class FakeServer implements HttpClientAdapter {
  /// The access token the server currently accepts.
  String validToken = 'new-access';

  /// What the refresh endpoint answers: status and body.
  (int, Map<String, dynamic>)? refreshAnswer;

  /// Fail the refresh with no response (offline).
  bool refreshOffline = false;

  /// Answer every non-refresh call with this error code instead.
  String? alwaysFailWith;

  /// Runs once while the next request waits for its answer.
  Future<void> Function()? whileRequestPending;

  /// Runs while the refresh waits for its answer.
  Future<void> Function()? whileRefreshing;

  int refreshCalls = 0;
  final List<String?> refreshTokensSent = [];
  final List<String?> authHeaders = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path == ApiEndpoints.refresh) {
      refreshCalls++;
      final body = options.data as Map<String, dynamic>;
      refreshTokensSent.add(body['refreshToken'] as String?);
      // Give queued requests time to pile up behind the refresh.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await whileRefreshing?.call();
      if (refreshOffline) {
        throw DioException.connectionError(
            requestOptions: options, reason: 'offline');
      }
      final (status, json) = refreshAnswer ??
          (
            200,
            {
              'success': true,
              'data': {
                'accessToken': 'new-access',
                'refreshToken': 'new-refresh',
              },
            }
          );
      return _json(status, json);
    }

    final auth = options.headers['Authorization'] as String?;
    authHeaders.add(auth);
    final pending = whileRequestPending;
    whileRequestPending = null;
    await pending?.call();
    if (alwaysFailWith != null) return _error(401, alwaysFailWith!);
    if (auth == 'Bearer $validToken') {
      return _json(200, {'success': true, 'data': options.path});
    }
    return _error(401, 'AUTH_TOKEN_EXPIRED');
  }

  ResponseBody _error(int status, String code) => _json(status, {
        'success': false,
        'error': {'statusCode': status, 'code': code, 'message': code},
      });

  ResponseBody _json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(jsonEncode(body), status, headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      });

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late FakeSessionStorage storage;
  late Dio dio;
  late int sessionEndedCalls;

  setUp(() {
    server = FakeServer();
    storage = FakeSessionStorage(
        accessToken: 'old-access', refreshToken: 'old-refresh');
    sessionEndedCalls = 0;

    final options = BaseOptions(baseUrl: 'https://api.test/');
    final plainDio = Dio(options)..httpClientAdapter = server;
    dio = Dio(options)
      ..httpClientAdapter = server
      ..interceptors.add(AuthSessionInterceptor(
        storage: storage,
        plainDio: plainDio,
        onSessionEnded: () => sessionEndedCalls++,
      ));
  });

  Future<Response<dynamic>> get(String path, {String token = 'old-access'}) =>
      dio.get<dynamic>(path,
          options: Options(headers: {'Authorization': 'Bearer $token'}));

  test('expired token: refreshes once, saves both tokens, retries', () async {
    final response = await get('api/v1/users/me');

    expect(response.statusCode, 200);
    expect(server.refreshCalls, 1);
    expect(server.refreshTokensSent, ['old-refresh']);
    expect(storage.accessToken, 'new-access');
    expect(storage.refreshToken, 'new-refresh');
    expect(server.authHeaders.last, 'Bearer new-access');
    expect(sessionEndedCalls, 0);
  });

  test('parallel expired requests share a single refresh', () async {
    final responses = await Future.wait([
      get('a'),
      get('b'),
      get('c'),
    ]);

    expect(responses.map((r) => r.statusCode), [200, 200, 200]);
    expect(server.refreshCalls, 1);
  });

  test('session invalid: clears tokens and ends the session once', () async {
    server.refreshAnswer = (
      401,
      {
        'success': false,
        'error': {'statusCode': 401, 'code': 'AUTH_SESSION_INVALID'},
      }
    );

    await expectLater(get('a'), throwsA(isA<DioException>()));
    await expectLater(get('b'), throwsA(isA<DioException>()));

    expect(storage.accessToken, isNull);
    expect(storage.refreshToken, isNull);
    expect(sessionEndedCalls, 1);
    expect(server.refreshCalls, 1);
  });

  test('offline during refresh keeps the session and reports no response',
      () async {
    server.refreshOffline = true;

    // Not the original 401: callers would take that as "signed out".
    await expectLater(
      get('a'),
      throwsA(isA<DioException>()
          .having((e) => e.type, 'type', DioExceptionType.connectionError)
          .having((e) => e.response, 'response', isNull)),
    );

    expect(storage.accessToken, 'old-access');
    expect(storage.refreshToken, 'old-refresh');
    expect(sessionEndedCalls, 0);
  });

  test('server error during refresh keeps the session and reports it',
      () async {
    server.refreshAnswer = (
      503,
      {
        'success': false,
        'error': {'statusCode': 503, 'code': 'SERVICE_UNAVAILABLE'},
      }
    );

    await expectLater(
      get('a'),
      throwsA(isA<DioException>()
          .having((e) => e.response?.statusCode, 'status', 503)),
    );

    expect(storage.refreshToken, 'old-refresh');
    expect(sessionEndedCalls, 0);
  });

  test('a retried request that fails again is not refreshed again', () async {
    server.validToken = 'never-valid';

    await expectLater(get('a'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 1);
    expect(server.authHeaders, ['Bearer old-access', 'Bearer new-access']);
  });

  test('no refresh token saved: session ended', () async {
    storage.refreshToken = null;

    await expectLater(get('a'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 0);
    expect(sessionEndedCalls, 1);
    expect(storage.accessToken, isNull);
  });

  test('invalid token: session ended without refreshing', () async {
    server.alwaysFailWith = 'AUTH_TOKEN_INVALID';

    await expectLater(get('a'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 0);
    expect(sessionEndedCalls, 1);
  });

  test('other errors pass through untouched', () async {
    server.alwaysFailWith = 'AUTH_TOKEN_MISSING';

    await expectLater(get('a'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 0);
    expect(sessionEndedCalls, 0);
    expect(storage.accessToken, 'old-access');
  });

  test('requests without a token are never refreshed', () async {
    await expectLater(dio.get<dynamic>('public'), throwsA(isA<DioException>()));

    expect(server.refreshCalls, 0);
  });

  group('a request from a session that has since ended', () {
    test("is not retried with the next account's token", () async {
      server.whileRequestPending = () async {
        // Signed out and into account B before A's answer arrived.
        await storage.clear();
        await storage.startSession(
            accessToken: 'b-access', refreshToken: 'b-refresh');
      };

      await expectLater(get('a'), throwsA(isA<DioException>()));

      expect(server.authHeaders, ['Bearer old-access']); // never replayed
      expect(server.refreshCalls, 0);
      expect(storage.accessToken, 'b-access');
    });

    test("doesn't end the next account's session", () async {
      server.alwaysFailWith = 'AUTH_TOKEN_INVALID';
      server.whileRequestPending = () async {
        await storage.clear();
        await storage.startSession(
            accessToken: 'b-access', refreshToken: 'b-refresh');
      };

      await expectLater(get('a'), throwsA(isA<DioException>()));

      expect(storage.accessToken, 'b-access');
      expect(sessionEndedCalls, 0);
    });

    test(
        'a token read before switching accounts is not replayed as the new one',
        () async {
      // A's token was read, then B signed in before the request went out.
      await storage.clear();
      await storage.startSession(
          accessToken: 'b-access', refreshToken: 'b-refresh');

      await expectLater(
          get('a', token: 'old-access'), throwsA(isA<DioException>()));

      expect(server.authHeaders, ['Bearer old-access']); // never replayed
      expect(server.refreshCalls, 0);
      expect(storage.accessToken, 'b-access');
      expect(sessionEndedCalls, 0);
    });

    test("is not retried with a token another sign-in is still saving",
        () async {
      server.whileRequestPending = () async {
        // B's sign-in has written its access token but isn't done yet: the
        // token is on disk but belongs to no session so far.
        storage.accessToken = 'b-access';
      };

      await expectLater(get('a'), throwsA(isA<DioException>()));

      expect(server.authHeaders, ['Bearer old-access']); // never replayed
      expect(server.refreshCalls, 0);
    });

    test('a renewal that finishes after sign-out is not saved', () async {
      server.whileRefreshing = () => storage.clear(); // signed out meanwhile

      await expectLater(get('a'), throwsA(isA<DioException>()));

      expect(storage.accessToken, isNull);
      expect(storage.refreshToken, isNull);
      expect(server.authHeaders, ['Bearer old-access']); // no retry
    });
  });
}

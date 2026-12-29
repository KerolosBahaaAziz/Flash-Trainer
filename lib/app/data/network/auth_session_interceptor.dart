import 'package:dio/dio.dart';

import '../providers/session_storage.dart';
import 'api_endpoints.dart';

/// Keeps the member signed in when the 15-minute access token expires
/// (contracts/session-renewal.md).
///
/// When a request fails with `401 AUTH_TOKEN_EXPIRED`, it asks the backend for
/// a new token pair with the saved refresh token, saves it, and repeats the
/// request once. The member never sees the failure.
///
/// The backend rotates refresh tokens and each one works only once, so two
/// refreshes must never run at the same time. [QueuedInterceptor] handles
/// errors one after another; a queued request that finds a newer token already
/// saved just repeats with it instead of refreshing again.
///
/// If the session can't be renewed (signed out elsewhere, unused for 30 days,
/// account deleted), the saved tokens are removed and [onSessionEnded] is
/// called once. A lost connection, 429 or 5xx during the refresh keeps the
/// session and fails the request with that error, not with a 401.
///
/// Tokens are never logged here.
class AuthSessionInterceptor extends QueuedInterceptor {
  AuthSessionInterceptor({
    required this.storage,
    required this.plainDio,
    required this.onSessionEnded,
  });

  final SessionStorage storage;

  /// A Dio with no interceptors, for the refresh call and the repeated
  /// request. Repeating through the main Dio would wait in this interceptor's
  /// own queue forever.
  final Dio plainDio;

  /// Called once when the saved session is removed, e.g. to show Sign In.
  final void Function() onSessionEnded;

  static const _retriedKey = 'authRetried';
  static const _bearer = 'Bearer ';

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    final code = _errorCode(err.response?.data);
    if (code == 'AUTH_TOKEN_INVALID') {
      await _endSession();
      return handler.next(err);
    }
    if (code != 'AUTH_TOKEN_EXPIRED') return handler.next(err);

    final options = err.requestOptions;
    final sent = options.headers['Authorization'];
    if (sent is! String ||
        !sent.startsWith(_bearer) ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    var token = await storage.readAccessToken();
    // Another request already ended the session.
    if (token == null || token.isEmpty) return handler.next(err);

    if (token == sent.substring(_bearer.length)) {
      final outcome = await _refresh();
      if (outcome.newAccessToken == null) {
        return handler.next(outcome.error ?? err);
      }
      token = outcome.newAccessToken!;
    }

    options.headers['Authorization'] = '$_bearer$token';
    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await plainDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshOutcome> _refresh() async {
    final refreshToken = await storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _endSession();
      return const _RefreshOutcome();
    }

    try {
      final response = await plainDio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = response.data?['data'];
      final access = data is Map ? data['accessToken'] : null;
      final refresh = data is Map ? data['refreshToken'] : null;
      if (access is! String || refresh is! String) {
        return const _RefreshOutcome();
      }
      await storage.saveTokens(accessToken: access, refreshToken: refresh);
      return _RefreshOutcome(newAccessToken: access);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // 400/401: the session is gone (AUTH_SESSION_EXPIRED / _INVALID).
      // No response, 429 or 5xx: try again later, keep the session.
      if (status == 400 || status == 401) {
        await _endSession();
      }
      // Always pass on the refresh's own error: forwarding the original
      // 401 would make callers (e.g. Startup) think the session ended and
      // delete it, when the server was only unreachable for a moment.
      return _RefreshOutcome(error: error);
    }
  }

  Future<void> _endSession() async {
    if (!await storage.hasSession()) return;
    await storage.clear();
    onSessionEnded();
  }

  static String? _errorCode(Object? body) {
    if (body is! Map) return null;
    final error = body['error'];
    return error is Map ? error['code']?.toString() : null;
  }
}

class _RefreshOutcome {
  const _RefreshOutcome({this.newAccessToken, this.error});

  /// Set when the refresh worked.
  final String? newAccessToken;

  /// The refresh's own error, when it failed with one.
  final DioException? error;
}

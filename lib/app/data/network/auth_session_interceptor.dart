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
/// Each request is tied to the session its token belongs to
/// ([SessionStorage.generationOf]). An answer that arrives after a sign-out or
/// a sign-in to another account is passed on untouched: no retry with the
/// new account's token, no refresh, and the newer session is never saved
/// over or cleared.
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
  static const _generationKey = 'sessionGeneration';
  static const _bearer = 'Bearer ';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // The session is the one the token belongs to, not the one current now:
    // the token may have been read before a sign-out or a sign-in to another
    // account. A token from no current session gets no number, so its 401s
    // are passed on untouched.
    final header = options.headers['Authorization'];
    if (header is String && header.startsWith(_bearer)) {
      final generation = storage.generationOf(header.substring(_bearer.length));
      if (generation != null) options.extra[_generationKey] = generation;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) return handler.next(err);

    final generation = err.requestOptions.extra[_generationKey];
    // Sent in a session that has ended since: not ours to fix or end.
    if (generation is! int || generation != storage.generation) {
      return handler.next(err);
    }

    final code = _errorCode(err.response?.data);
    if (code == 'AUTH_TOKEN_INVALID') {
      await _endSession(generation);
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
    // Only ever retry with a token of the request's own session: the one
    // saved now may already be another account's (e.g. mid sign-in).
    if (token == null ||
        token.isEmpty ||
        generation != storage.generation ||
        storage.generationOf(token) != generation) {
      return handler.next(err);
    }

    if (token == sent.substring(_bearer.length)) {
      final outcome = await _refresh(generation);
      if (outcome.newAccessToken == null) {
        return handler.next(outcome.error ?? err);
      }
      token = outcome.newAccessToken!;
    }
    // Otherwise an earlier request of this same session already renewed it.

    options.headers['Authorization'] = '$_bearer$token';
    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await plainDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<_RefreshOutcome> _refresh(int generation) async {
    final refreshToken = await storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _endSession(generation);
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
      // Signed out (or into another account) while renewing: drop it.
      final saved = await storage.saveRenewedTokens(
        generation: generation,
        accessToken: access,
        refreshToken: refresh,
      );
      return saved
          ? _RefreshOutcome(newAccessToken: access)
          : const _RefreshOutcome();
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // 400/401: the session is gone (AUTH_SESSION_EXPIRED / _INVALID).
      // No response, 429 or 5xx: try again later, keep the session.
      if (status == 400 || status == 401) {
        await _endSession(generation);
      }
      // Always pass on the refresh's own error: forwarding the original
      // 401 would make callers (e.g. Startup) think the session ended and
      // delete it, when the server was only unreachable for a moment.
      return _RefreshOutcome(error: error);
    }
  }

  Future<void> _endSession(int generation) async {
    if (await storage.clearIfCurrent(generation)) onSessionEnded();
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

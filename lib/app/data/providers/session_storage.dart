import 'dart:async';
import 'dart:collection';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../values/keys.dart';

/// The signed-in session saved on this device (access + refresh token).
///
/// Tokens live only in secure storage (constitution IV). "Signed in on this
/// phone" means an access token is saved; it is not checked for expiry here.
///
/// Every sign-in and sign-out starts a new [generation], and each access
/// token is remembered with the generation it belongs to ([generationOf]).
/// A request is matched to a session by the token it actually carries, not
/// by when it was sent, so a late answer from a previous session
/// (e.g. account A's request finishing after B signed in) can be told apart
/// and must not change the current one: see [saveRenewedTokens] and
/// [clearIfCurrent]. All writes run one at a time, so such a check and the
/// write that follows can't be interleaved with a sign-in or sign-out.
///
/// Invariant: a sign-in or sign-out moves to the next generation and forgets
/// every known token *before* it touches the disk. While it writes, a token
/// read is linked to no session; the new token is linked to the new
/// generation only once both writes succeed. So no request of the old
/// session can match a token of the new one, at any moment.
class SessionStorage {
  SessionStorage({FlutterSecureStorage? secureStorage})
      : _storage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  // Shared by every instance: several parts of the app create their own.
  static int _generation = 0;
  static bool _writing = false;

  /// True while a sign-in or sign-out changes the saved tokens.
  static bool _switching = false;
  static final _waiting = Queue<Completer<void>>();

  /// Which session each known access token belongs to. Only the current
  /// session's tokens are kept; any other token counts as from the past.
  static final _tokenSessions = <String, int>{};

  /// Which session is current; changes on every sign-in and sign-out.
  int get generation => _generation;

  Future<String?> readAccessToken() async {
    final before = _generation;
    final switchingBefore = _switching;
    final token = await _storage.read(key: AppKeys.accessToken);
    // Saved before this app run (or read for the first time): it belongs to
    // the current session, unless a sign-in or sign-out ran during the read.
    if (token != null &&
        token.isNotEmpty &&
        before == _generation &&
        !switchingBefore &&
        !_switching) {
      _tokenSessions.putIfAbsent(token, () => before);
    }
    return token;
  }

  /// The session [accessToken] belongs to, or null when it is not the
  /// current session's (signed out since, or never seen).
  int? generationOf(String accessToken) => _tokenSessions[accessToken];

  Future<String?> readRefreshToken() =>
      _storage.read(key: AppKeys.refreshToken);

  /// Saves the tokens of a new sign-in or registration.
  Future<void> startSession({
    required String accessToken,
    required String refreshToken,
  }) =>
      _serial(() => _switchSession(() async {
            await _write(accessToken, refreshToken);
            // Only once both are saved does the token belong to the session.
            _tokenSessions[accessToken] = _generation;
          }));

  /// Saves a renewed pair for the session [generation] was taken from.
  /// Returns false, saving nothing, when that session has since ended. The
  /// backend rotates refresh tokens, so both are replaced together.
  Future<bool> saveRenewedTokens({
    required int generation,
    required String accessToken,
    required String refreshToken,
  }) =>
      _serial(() async {
        if (generation != _generation) return false;
        await _write(accessToken, refreshToken);
        _tokenSessions[accessToken] = generation;
        return true;
      });

  Future<bool> hasSession() async {
    final token = await readAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Removes the saved session (sign-out, account deleted, password reset).
  Future<void> clear() => _serial(() => _switchSession(_delete));

  /// Removes the saved session only if it is still the one [generation]
  /// was taken from and something is saved. Returns whether it did.
  Future<bool> clearIfCurrent(int generation) => _serial(() async {
        if (generation != _generation || !await hasSession()) return false;
        await _switchSession(_delete);
        return true;
      });

  /// Ends the current session before [change] touches the disk (see the
  /// class invariant). If [change] fails, the old session stays ended and
  /// whatever is on disk is linked to no session.
  static Future<void> _switchSession(Future<void> Function() change) async {
    _generation++;
    _tokenSessions.clear();
    _switching = true;
    try {
      await change();
    } finally {
      _switching = false;
    }
  }

  Future<void> _write(String accessToken, String refreshToken) async {
    await _storage.write(key: AppKeys.accessToken, value: accessToken);
    await _storage.write(key: AppKeys.refreshToken, value: refreshToken);
  }

  Future<void> _delete() async {
    await _storage.delete(key: AppKeys.accessToken);
    await _storage.delete(key: AppKeys.refreshToken);
  }

  /// Runs [action] when no other write is running. Each waiter gets its
  /// own completer, so nothing depends on a future made elsewhere.
  static Future<T> _serial<T>(Future<T> Function() action) async {
    while (_writing) {
      final turn = Completer<void>();
      _waiting.add(turn);
      await turn.future;
    }
    _writing = true;
    try {
      return await action();
    } finally {
      _writing = false;
      if (_waiting.isNotEmpty) _waiting.removeFirst().complete();
    }
  }
}

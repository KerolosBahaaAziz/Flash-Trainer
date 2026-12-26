/// Why an email-link or verification request failed, in terms the screens
/// can act on (data-model.md `AuthFailure`).
enum AuthFailureType {
  /// `AUTH_LINK_EXPIRED`: verification older than 24 h, reset older than 1 h.
  linkExpired,

  /// `AUTH_LINK_USED`: the reset link was already used.
  linkUsed,

  /// `AUTH_LINK_INVALID` (unknown, tampered or replaced by a newer request),
  /// or a malformed token rejected by validation.
  linkInvalid,

  /// `AUTH_EMAIL_ALREADY_VERIFIED`, returned by Resend.
  emailAlreadyVerified,

  /// The server rejected the new password itself; the link is still usable.
  weakPassword,

  /// `AUTH_TOKEN_*`: the saved sign-in is missing, invalid or expired.
  sessionExpired,

  /// `RATE_LIMIT_EXCEEDED`.
  rateLimited,

  /// No response from the server (no connection, timeout).
  network,

  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.type, this.message);

  final AuthFailureType type;

  /// The server's message, or a default for [AuthFailureType.network].
  final String message;

  @override
  String toString() => message;
}

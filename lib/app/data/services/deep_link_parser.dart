/// The kinds of email link the backend sends (`links.page.ts` in the backend).
enum DeepLinkType {
  verifyEmail('verify-email'),
  resetPassword('reset-password');

  const DeepLinkType(this.host);

  /// The URI host the backend uses for this type, e.g. `reset-password`.
  final String host;
}

/// A recognised email link: which screen to open and the token to send back.
class DeepLink {
  const DeepLink({required this.type, required this.token});

  final DeepLinkType type;

  /// Opaque secret from the email. Never log or display it.
  final String token;

  @override
  bool operator ==(Object other) =>
      other is DeepLink && other.type == type && other.token == token;

  @override
  int get hashCode => Object.hash(type, token);

  /// Deliberately omits [token].
  @override
  String toString() => 'DeepLink(${type.host})';
}

const String deepLinkScheme = 'flashtrainer';

/// Parses `flashtrainer://<type>?token=<token>`.
///
/// Returns `null` for anything else: another scheme, an unknown type, or a
/// missing or empty token. The token is returned exactly as decoded by [Uri].
DeepLink? parseDeepLink(Uri uri) {
  if (uri.scheme.toLowerCase() != deepLinkScheme) return null;

  final host = uri.host.toLowerCase();
  DeepLinkType? type;
  for (final candidate in DeepLinkType.values) {
    if (candidate.host == host) type = candidate;
  }
  if (type == null) return null;

  final token = uri.queryParameters['token'];
  if (token == null || token.isEmpty) return null;

  return DeepLink(type: type, token: token);
}

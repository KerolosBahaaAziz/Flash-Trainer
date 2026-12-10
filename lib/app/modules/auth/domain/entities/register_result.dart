import 'auth_tokens.dart';
import 'auth_user.dart';

class RegisterResult {
  const RegisterResult(
      {required this.user,
      required this.tokens,
      this.requestId,
      this.timestamp});
  final AuthUser user;
  final AuthTokens tokens;
  final String? requestId;
  final DateTime? timestamp;
}

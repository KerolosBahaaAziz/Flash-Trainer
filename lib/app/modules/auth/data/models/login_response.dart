import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/login_result.dart';

class LoginResponse {
  const LoginResponse({
    required this.user,
    required this.tokens,
    this.requestId,
    this.timestamp,
  });

  final AuthUser user;
  final AuthTokens tokens;
  final String? requestId;
  final DateTime? timestamp;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final u = data['user'] as Map<String, dynamic>;
    final t = data['tokens'] as Map<String, dynamic>;
    final meta = json['meta'] as Map<String, dynamic>?;
    DateTime? date(dynamic v) =>
        v == null ? null : DateTime.tryParse(v.toString());

    return LoginResponse(
      user: AuthUser(
        id: u['id'].toString(),
        fullName: u['fullName'].toString(),
        username: u['username'].toString(),
        email: u['email'].toString(),
        isEmailVerified: u['isEmailVerified'] as bool? ?? false,
        phone: u['phone']?.toString(),
        createdAt: date(u['createdAt']),
        isOnboarded: u['isOnboarded'] as bool? ?? false,
      ),
      tokens: AuthTokens(
        tokenType: t['tokenType'].toString(),
        accessToken: t['accessToken'].toString(),
        accessTokenExpiresAt: date(t['accessTokenExpiresAt']),
        refreshToken: t['refreshToken'].toString(),
        refreshTokenExpiresAt: date(t['refreshTokenExpiresAt']),
      ),
      requestId: meta?['requestId']?.toString(),
      timestamp: date(meta?['timestamp']),
    );
  }

  LoginResult toEntity() => LoginResult(
        user: user,
        tokens: tokens,
        requestId: requestId,
        timestamp: timestamp,
      );
}

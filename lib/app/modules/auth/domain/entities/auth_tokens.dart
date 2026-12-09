class AuthTokens {
  const AuthTokens(
      {required this.tokenType,
      required this.accessToken,
      this.accessTokenExpiresAt,
      required this.refreshToken,
      this.refreshTokenExpiresAt});
  final String tokenType, accessToken, refreshToken;
  final DateTime? accessTokenExpiresAt, refreshTokenExpiresAt;
}

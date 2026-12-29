class AuthUser {
  const AuthUser(
      {required this.id,
      required this.fullName,
      required this.username,
      required this.email,
      required this.isEmailVerified,
      this.phone,
      this.createdAt,
      this.isOnboarded = false});
  final String id, fullName, username, email;
  final bool isEmailVerified;
  final String? phone;
  final DateTime? createdAt;

  /// `false` until the member finished or skipped onboarding (on any device).
  final bool isOnboarded;
}

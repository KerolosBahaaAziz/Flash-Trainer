/// What the Set New Password screen sends (data-model.md `ResetPasswordParams`).
class ResetPasswordParams {
  const ResetPasswordParams({
    required this.token,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });

  /// From the reset link.
  final String token;

  /// Sent as typed, never trimmed.
  final String newPassword;
  final String newPasswordConfirmation;

  /// Deliberately omits every value.
  @override
  String toString() => 'ResetPasswordParams(***)';
}

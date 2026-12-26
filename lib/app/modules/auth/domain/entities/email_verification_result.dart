/// Result of confirming a verification link (data-model.md
/// `EmailVerificationResult`).
class EmailVerificationResult {
  const EmailVerificationResult({
    required this.isEmailVerified,
    required this.alreadyVerified,
  });

  final bool isEmailVerified;

  /// `true` when the email was verified before this link was opened. Not an
  /// error.
  final bool alreadyVerified;
}

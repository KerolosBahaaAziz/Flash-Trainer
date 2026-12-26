import '../../domain/entities/email_verification_result.dart';

/// `data` of the email-verification confirm response
/// (backend: src/modules/auth/dto/email-verification-result.dto.ts).
class EmailVerificationResultResponse {
  const EmailVerificationResultResponse({
    required this.isEmailVerified,
    required this.alreadyVerified,
  });

  /// Reads the whole `{success, data, meta}` envelope.
  factory EmailVerificationResultResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return EmailVerificationResultResponse(
      isEmailVerified: data['isEmailVerified'] == true,
      alreadyVerified: data['alreadyVerified'] == true,
    );
  }

  final bool isEmailVerified;
  final bool alreadyVerified;

  EmailVerificationResult toEntity() => EmailVerificationResult(
        isEmailVerified: isEmailVerified,
        alreadyVerified: alreadyVerified,
      );
}

/// Body of `POST /api/v1/auth/email-verification/confirm`
/// (backend: src/modules/auth/dto/confirm-email-verification.dto.ts).
class ConfirmEmailVerificationRequest {
  const ConfirmEmailVerificationRequest({required this.token});

  final String token;

  Map<String, dynamic> toJson() => {'token': token};
}

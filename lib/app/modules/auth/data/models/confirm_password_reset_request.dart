import '../../domain/entities/reset_password_params.dart';

/// Body of `POST /api/v1/auth/password-reset/confirm`
/// (backend: src/modules/auth/dto/confirm-password-reset.dto.ts).
class ConfirmPasswordResetRequest {
  const ConfirmPasswordResetRequest({
    required this.token,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });

  factory ConfirmPasswordResetRequest.fromParams(ResetPasswordParams p) =>
      ConfirmPasswordResetRequest(
        token: p.token,
        newPassword: p.newPassword,
        newPasswordConfirmation: p.newPasswordConfirmation,
      );

  final String token;
  final String newPassword;
  final String newPasswordConfirmation;

  Map<String, dynamic> toJson() => {
        'token': token,
        'newPassword': newPassword,
        'newPasswordConfirmation': newPasswordConfirmation,
      };
}

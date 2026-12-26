import '../../../../data/models/base_response.dart';
import '../entities/auth_failure.dart';
import '../entities/change_password_params.dart';
import '../entities/email_verification_result.dart';
import '../entities/login_params.dart';
import '../entities/login_result.dart';
import '../entities/register_params.dart';
import '../entities/register_result.dart';
import '../entities/reset_password_params.dart';

abstract class AuthRepository {
  Future<void> logout(String refreshToken);

  Future<RegisterResult> register(RegisterParams params);

  Future<LoginResult> login(LoginParams params);

  Future<BaseResponse> forgetPassword(String email);

  Future<BaseResponse> changePassword(ChangePasswordParams params);

  Future<BaseResponse> deleteAccount(String password, String accessToken);

  /// Sends a new verification email. Needs a valid sign-in.
  /// Throws [AuthFailure].
  Future<void> sendEmailVerification({required String accessToken});

  /// Confirms the email with the token from a verification link. Works
  /// signed out. Throws [AuthFailure].
  Future<EmailVerificationResult> confirmEmailVerification(String token);

  /// Sets a new password from a reset link. On success the backend signs out
  /// every device. Throws [AuthFailure].
  Future<void> confirmPasswordReset(ResetPasswordParams params);
}

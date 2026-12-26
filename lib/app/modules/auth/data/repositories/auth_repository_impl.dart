import '../../../../data/models/base_response.dart';
import '../../../../data/network/api_exception.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/change_password_params.dart';
import '../../domain/entities/email_verification_result.dart';
import '../../domain/entities/login_params.dart';
import '../../domain/entities/login_result.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/entities/register_result.dart';
import '../../domain/entities/reset_password_params.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/confirm_email_verification_request.dart';
import '../models/confirm_password_reset_request.dart';
import '../models/logout_request.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remoteDataSource});

  final AuthRemoteDataSource remoteDataSource;

  @override
  Future<void> logout(String refreshToken) {
    final request = LogoutRequest(refreshToken: refreshToken);
    return remoteDataSource.logout(request);
  }

  @override
  Future<RegisterResult> register(RegisterParams params) async {
    final response = await remoteDataSource.register(params);
    return response.toEntity();
  }

  @override
  Future<LoginResult> login(LoginParams params) async {
    final response = await remoteDataSource.login(params);
    return response.toEntity();
  }

  @override
  Future<BaseResponse> forgetPassword(String email) {
    return remoteDataSource.forgetPassword(email);
  }

  @override
  Future<BaseResponse> changePassword(ChangePasswordParams params) {
    return remoteDataSource.changePassword(params);
  }

  @override
  Future<BaseResponse> deleteAccount(String password, String accessToken) {
    return remoteDataSource.deleteAccount(password, accessToken: accessToken);
  }

  @override
  Future<void> sendEmailVerification({required String accessToken}) async {
    try {
      await remoteDataSource.sendEmailVerification(accessToken: accessToken);
    } catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<EmailVerificationResult> confirmEmailVerification(String token) async {
    try {
      final response = await remoteDataSource.confirmEmailVerification(
        ConfirmEmailVerificationRequest(token: token),
      );
      return response.toEntity();
    } catch (error) {
      throw _toFailure(error);
    }
  }

  @override
  Future<void> confirmPasswordReset(ResetPasswordParams params) async {
    try {
      await remoteDataSource.confirmPasswordReset(
        ConfirmPasswordResetRequest.fromParams(params),
      );
    } catch (error) {
      throw _toFailure(error);
    }
  }
}

/// Turns an error from the data source into a domain [AuthFailure]
/// (data-model.md `AuthFailure.type`). Codes come from the backend's
/// `src/common/errors/error-codes.ts`.
AuthFailure _toFailure(Object error) {
  if (error is AuthFailure) return error;
  if (error is! ApiException) {
    return const AuthFailure(
      AuthFailureType.unknown,
      'Something went wrong. Please try again.',
    );
  }

  bool hasDetailOn(String field) => error.details.any((d) => d.field == field);

  final AuthFailureType type;
  switch (error.code) {
    case 'AUTH_LINK_EXPIRED':
      type = AuthFailureType.linkExpired;
    case 'AUTH_LINK_USED':
      type = AuthFailureType.linkUsed;
    case 'AUTH_LINK_INVALID':
      type = AuthFailureType.linkInvalid;
    case 'AUTH_EMAIL_ALREADY_VERIFIED':
      type = AuthFailureType.emailAlreadyVerified;
    case 'AUTH_TOKEN_MISSING':
    case 'AUTH_TOKEN_INVALID':
    case 'AUTH_TOKEN_EXPIRED':
      type = AuthFailureType.sessionExpired;
    case 'RATE_LIMIT_EXCEEDED':
      type = AuthFailureType.rateLimited;
    case 'VALIDATION_FAILED' when hasDetailOn('newPassword'):
      type = AuthFailureType.weakPassword;
    case 'VALIDATION_FAILED' when hasDetailOn('token'):
      type = AuthFailureType.linkInvalid;
    default:
      // No HTTP response at all: no connection, timeout.
      type = error.statusCode == null
          ? AuthFailureType.network
          : AuthFailureType.unknown;
  }
  return AuthFailure(type, error.toString());
}

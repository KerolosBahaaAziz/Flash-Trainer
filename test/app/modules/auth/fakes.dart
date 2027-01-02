import 'package:flash_trainer_app_bloc/app/data/models/base_response.dart';
import 'package:flash_trainer_app_bloc/app/data/network/dio_client.dart';
import 'package:flash_trainer_app_bloc/app/data/providers/session_storage.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/datasources/auth_remote_datasource.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/confirm_email_verification_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/confirm_password_reset_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/email_verification_result_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/login_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/logout_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/register_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/change_password_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/email_verification_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/login_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/login_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/register_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/register_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/reset_password_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/repositories/auth_repository.dart';

/// Session store kept in memory.
class FakeSessionStorage implements SessionStorage {
  FakeSessionStorage({this.accessToken, this.refreshToken}) {
    if (accessToken != null) tokenSessions[accessToken!] = generation;
  }

  /// Which session each known access token belongs to.
  final tokenSessions = <String, int>{};

  @override
  int? generationOf(String accessToken) => tokenSessions[accessToken];

  String? accessToken;
  String? refreshToken;
  int clearCalls = 0;
  int saveCalls = 0;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  int generation = 0;

  @override
  Future<void> startSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    generation++;
    saveCalls++;
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    tokenSessions
      ..clear()
      ..[accessToken] = generation;
  }

  @override
  Future<bool> saveRenewedTokens({
    required int generation,
    required String accessToken,
    required String refreshToken,
  }) async {
    if (generation != this.generation) return false;
    saveCalls++;
    tokenSessions[accessToken] = generation;
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    return true;
  }

  @override
  Future<bool> hasSession() async =>
      accessToken != null && accessToken!.isNotEmpty;

  @override
  Future<void> clear() async {
    generation++;
    clearCalls++;
    tokenSessions.clear();
    accessToken = null;
    refreshToken = null;
  }

  @override
  Future<bool> clearIfCurrent(int generation) async {
    if (generation != this.generation || !await hasSession()) return false;
    await clear();
    return true;
  }
}

/// Data source whose calls run the given handlers; calls these tests don't
/// use throw.
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  Future<void> Function(ConfirmPasswordResetRequest request)? onConfirmReset;
  Future<EmailVerificationResultResponse> Function(
      ConfirmEmailVerificationRequest request)? onConfirmEmail;
  Future<void> Function(String accessToken)? onSendVerification;

  ConfirmPasswordResetRequest? lastResetRequest;

  @override
  Future<EmailVerificationResultResponse> confirmEmailVerification(
          ConfirmEmailVerificationRequest request) =>
      onConfirmEmail!(request);

  @override
  Future<void> confirmPasswordReset(ConfirmPasswordResetRequest request) {
    lastResetRequest = request;
    return onConfirmReset!(request);
  }

  @override
  Future<void> sendEmailVerification({required String accessToken}) =>
      onSendVerification!(accessToken);

  @override
  DioClient get client => throw UnimplementedError();
  @override
  Future<BaseResponse> changePassword(ChangePasswordParams params,
          {String? accessToken}) =>
      throw UnimplementedError();
  @override
  Future<BaseResponse> deleteAccount(String password,
          {required String accessToken}) =>
      throw UnimplementedError();
  @override
  Future<BaseResponse> forgetPassword(String email) =>
      throw UnimplementedError();
  @override
  Future<LoginResponse> login(LoginParams params) => throw UnimplementedError();
  @override
  Future<void> logout(LogoutRequest request) => throw UnimplementedError();
  @override
  Future<RegisterResponse> register(RegisterParams params) =>
      throw UnimplementedError();
}

/// Repository whose calls run the given handlers.
class FakeAuthRepository implements AuthRepository {
  Future<void> Function(ResetPasswordParams params)? onConfirmReset;
  Future<EmailVerificationResult> Function(String token)? onConfirmEmail;
  Future<void> Function(String accessToken)? onSendVerification;
  Future<BaseResponse> Function(String email)? onForgetPassword;
  Future<RegisterResult> Function(RegisterParams params)? onRegister;
  Future<LoginResult> Function(LoginParams params)? onLogin;

  @override
  Future<EmailVerificationResult> confirmEmailVerification(String token) =>
      onConfirmEmail!(token);

  @override
  Future<void> confirmPasswordReset(ResetPasswordParams params) =>
      onConfirmReset!(params);

  @override
  Future<void> sendEmailVerification({required String accessToken}) =>
      onSendVerification!(accessToken);

  @override
  Future<BaseResponse> forgetPassword(String email) => onForgetPassword!(email);

  @override
  Future<BaseResponse> changePassword(ChangePasswordParams params) =>
      throw UnimplementedError();
  @override
  Future<BaseResponse> deleteAccount(String password, String accessToken) =>
      throw UnimplementedError();
  @override
  Future<LoginResult> login(LoginParams params) =>
      onLogin?.call(params) ?? (throw UnimplementedError());
  @override
  Future<void> logout(String refreshToken) => throw UnimplementedError();
  @override
  Future<RegisterResult> register(RegisterParams params) =>
      onRegister?.call(params) ?? (throw UnimplementedError());
}

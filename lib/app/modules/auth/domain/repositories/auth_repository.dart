import '../../../../data/models/base_response.dart';
import '../entities/change_password_params.dart';
import '../entities/login_params.dart';
import '../entities/login_result.dart';
import '../entities/register_params.dart';
import '../entities/register_result.dart';

abstract class AuthRepository {
  Future<void> logout(String refreshToken);

  Future<RegisterResult> register(RegisterParams params);

  Future<LoginResult> login(LoginParams params);

  Future<BaseResponse> forgetPassword(String email);

  Future<BaseResponse> changePassword(ChangePasswordParams params);

  Future<BaseResponse> deleteAccount(String password, String accessToken);

  Future<void> sendEmailVerification({required String accessToken});
}

import '../../../../data/models/base_response.dart';
import '../../domain/entities/change_password_params.dart';
import '../../domain/entities/login_params.dart';
import '../../domain/entities/login_result.dart';
import '../../domain/entities/register_params.dart';
import '../../domain/entities/register_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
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
  Future<void> sendEmailVerification({required String accessToken}) {
    return remoteDataSource.sendEmailVerification(accessToken: accessToken);
  }
}

import '../../../auth/domain/repositories/auth_repository.dart';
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
}

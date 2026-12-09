import '../entities/login_params.dart';
import '../entities/login_result.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this.repository);
  final AuthRepository repository;

  Future<LoginResult> call(LoginParams params) => repository.login(params);
}

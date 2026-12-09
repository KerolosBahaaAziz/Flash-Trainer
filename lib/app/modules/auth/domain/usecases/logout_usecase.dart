import '../repositories/auth_repository.dart';
import '../entities/register_params.dart';
import '../entities/register_result.dart';

class LogoutUseCase {
  const LogoutUseCase(this.repository);

  final AuthRepository repository;

  Future<void> call(String refreshToken) {
    return repository.logout(refreshToken);
  }

  Future<RegisterResult> callToRegister(RegisterParams params) =>
      repository.register(params);

}

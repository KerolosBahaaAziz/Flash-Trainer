import '../entities/register_params.dart';
import '../entities/register_result.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {

  const RegisterUseCase(this.repository);
  final AuthRepository repository;

  Future<RegisterResult> call(RegisterParams params) =>
      repository.register(params);
}

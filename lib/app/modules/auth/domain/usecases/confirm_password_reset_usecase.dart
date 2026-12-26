import '../entities/reset_password_params.dart';
import '../repositories/auth_repository.dart';

class ConfirmPasswordResetUseCase {
  const ConfirmPasswordResetUseCase(this.repository);
  final AuthRepository repository;

  Future<void> call(ResetPasswordParams params) =>
      repository.confirmPasswordReset(params);
}

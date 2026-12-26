import '../entities/email_verification_result.dart';
import '../repositories/auth_repository.dart';

class ConfirmEmailVerificationUseCase {
  const ConfirmEmailVerificationUseCase(this.repository);
  final AuthRepository repository;

  Future<EmailVerificationResult> call(String token) =>
      repository.confirmEmailVerification(token);
}

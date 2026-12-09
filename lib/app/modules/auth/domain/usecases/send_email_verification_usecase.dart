import '../repositories/auth_repository.dart';

class SendEmailVerificationUseCase {
  const SendEmailVerificationUseCase(this.repository);

  final AuthRepository repository;

  Future<void> call({required String accessToken}) {
    return repository.sendEmailVerification(accessToken: accessToken);
  }
}

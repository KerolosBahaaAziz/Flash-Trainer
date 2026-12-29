import '../entities/user_account.dart';
import '../repositories/user_repository.dart';

class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this.repository);
  final UserRepository repository;

  Future<UserAccount> call() => repository.getCurrentUser();
}

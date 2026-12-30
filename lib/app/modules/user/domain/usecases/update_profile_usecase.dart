import '../entities/profile_changes.dart';
import '../entities/user_account.dart';
import '../repositories/user_repository.dart';

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this.repository);
  final UserRepository repository;

  Future<UserAccount> call(ProfileChanges changes) =>
      repository.updateProfile(changes);
}

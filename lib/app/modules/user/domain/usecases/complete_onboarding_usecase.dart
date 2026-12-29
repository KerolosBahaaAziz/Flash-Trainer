import '../entities/profile_details.dart';
import '../entities/user_account.dart';
import '../repositories/user_repository.dart';

class CompleteOnboardingUseCase {
  const CompleteOnboardingUseCase(this.repository);
  final UserRepository repository;

  /// Sends [details] (empty = skip) and returns the onboarded account.
  Future<UserAccount> call(ProfileDetails details) =>
      repository.completeOnboarding(details);
}

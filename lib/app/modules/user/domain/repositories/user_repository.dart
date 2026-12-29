import '../entities/profile_changes.dart';
import '../entities/profile_details.dart';
import '../entities/user_account.dart';

/// The signed-in member's own account on the backend (Users API).
///
/// Failures are thrown as `ApiException` (no response → `statusCode == null`).
abstract class UserRepository {
  /// The account, including `isOnboarded` and the profile.
  Future<UserAccount> getCurrentUser();

  /// Finishes onboarding with [details]; empty details means "skip".
  Future<UserAccount> completeOnboarding(ProfileDetails details);

  /// Applies only the fields present in [changes].
  Future<UserAccount> updateProfile(ProfileChanges changes);
}

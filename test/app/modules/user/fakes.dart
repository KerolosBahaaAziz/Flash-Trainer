import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_changes.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_details.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/user_account.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/repositories/user_repository.dart';

/// An account with every field filled.
final fullAccount = UserAccount(
  id: 'u1',
  fullName: 'Ada Lovelace',
  username: 'ada',
  email: 'ada@example.com',
  isEmailVerified: true,
  isOnboarded: true,
  phone: '+201234567890',
  createdAt: DateTime.utc(2026, 1, 2, 3, 4, 5),
  dateOfBirth: DateTime.utc(2001, 5, 14),
  gender: Gender.female,
  heightCm: 165.5,
  weightKg: 60,
);

/// An account that hasn't been onboarded and has no profile values.
const emptyAccount = UserAccount(
  id: 'u2',
  fullName: 'New Member',
  username: 'newbie',
  email: 'new@example.com',
  isEmailVerified: false,
  isOnboarded: false,
);

/// Repository whose calls run the given handlers and record their input.
class FakeUserRepository implements UserRepository {
  Future<UserAccount> Function()? onGetCurrentUser;
  Future<UserAccount> Function(ProfileDetails details)? onCompleteOnboarding;
  Future<UserAccount> Function(ProfileChanges changes)? onUpdateProfile;

  int getCurrentUserCalls = 0;
  final List<ProfileDetails> onboardingCalls = [];
  final List<ProfileChanges> updateCalls = [];

  @override
  Future<UserAccount> getCurrentUser() {
    getCurrentUserCalls++;
    return onGetCurrentUser!();
  }

  @override
  Future<UserAccount> completeOnboarding(ProfileDetails details) {
    onboardingCalls.add(details);
    return onCompleteOnboarding!(details);
  }

  @override
  Future<UserAccount> updateProfile(ProfileChanges changes) {
    updateCalls.add(changes);
    return onUpdateProfile!(changes);
  }
}

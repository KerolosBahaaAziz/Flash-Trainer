import '../../domain/entities/profile_changes.dart';
import '../../domain/entities/profile_details.dart';
import '../../domain/entities/user_account.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_datasource.dart';
import '../models/onboarding_request.dart';
import '../models/update_profile_request.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required this.remoteDataSource});

  final UserRemoteDataSource remoteDataSource;

  @override
  Future<UserAccount> getCurrentUser() async =>
      (await remoteDataSource.getMe()).toEntity();

  @override
  Future<UserAccount> completeOnboarding(ProfileDetails details) async =>
      (await remoteDataSource
              .completeOnboarding(OnboardingRequest.fromDetails(details)))
          .toEntity();

  @override
  Future<UserAccount> updateProfile(ProfileChanges changes) async =>
      (await remoteDataSource
              .updateProfile(UpdateProfileRequest.fromChanges(changes)))
          .toEntity();
}

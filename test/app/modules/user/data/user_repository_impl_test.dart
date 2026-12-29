import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/data/models/user_account_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/data/repositories/user_repository_impl.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/field_change.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_changes.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_details.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeUserRemoteDataSource remote;
  late UserRepositoryImpl repository;
  final response = UserAccountResponse(account: fullAccount);

  setUp(() {
    remote = FakeUserRemoteDataSource();
    repository = UserRepositoryImpl(remoteDataSource: remote);
  });

  test('getCurrentUser returns the account', () async {
    remote.onGetMe = () async => response;

    expect(await repository.getCurrentUser(), same(fullAccount));
  });

  test('completeOnboarding sends the details as the request body', () async {
    remote.onCompleteOnboarding = (_) async => response;

    await repository.completeOnboarding(const ProfileDetails(weightKg: 70));

    expect(remote.lastOnboardingRequest!.toJson(), {'weightKg': 70.0});
  });

  test('skip sends an empty body', () async {
    remote.onCompleteOnboarding = (_) async => response;

    await repository.completeOnboarding(const ProfileDetails());

    expect(remote.lastOnboardingRequest!.toJson(), isEmpty);
  });

  test('updateProfile sends only the changes', () async {
    remote.onUpdateProfile = (_) async => response;

    final account = await repository
        .updateProfile(const ProfileChanges(heightCm: FieldChange(null)));

    expect(account, same(fullAccount));
    expect(remote.lastUpdateRequest!.toJson(), {'heightCm': null});
  });

  test('errors are passed through unchanged', () {
    const error = ApiException(
      message: 'bad',
      statusCode: 400,
      code: 'VALIDATION_FAILED',
      details: [ApiErrorDetail(field: 'heightCm')],
    );
    remote.onUpdateProfile = (_) async => throw error;

    expect(() => repository.updateProfile(const ProfileChanges()),
        throwsA(same(error)));
  });
}

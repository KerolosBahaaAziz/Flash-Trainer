import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/field_change.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_changes.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_details.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/complete_onboarding_usecase.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/get_current_user_usecase.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeUserRepository repository;

  setUp(() => repository = FakeUserRepository());

  test('GetCurrentUserUseCase returns the account', () async {
    repository.onGetCurrentUser = () async => fullAccount;

    expect(await GetCurrentUserUseCase(repository)(), same(fullAccount));
  });

  test('GetCurrentUserUseCase rethrows failures', () {
    repository.onGetCurrentUser =
        () async => throw const ApiException(message: 'offline');

    expect(() => GetCurrentUserUseCase(repository)(),
        throwsA(isA<ApiException>()));
  });

  test('CompleteOnboardingUseCase passes the details', () async {
    const details = ProfileDetails(heightCm: 180);
    repository.onCompleteOnboarding = (_) async => fullAccount;

    final account = await CompleteOnboardingUseCase(repository)(details);

    expect(account, same(fullAccount));
    expect(repository.onboardingCalls.single, same(details));
  });

  test('UpdateProfileUseCase passes the changes', () async {
    const changes = ProfileChanges(weightKg: FieldChange(74));
    repository.onUpdateProfile = (_) async => fullAccount;

    await UpdateProfileUseCase(repository)(changes);

    expect(repository.updateCalls.single, same(changes));
  });
}

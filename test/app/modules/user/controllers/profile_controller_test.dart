import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/profile_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/get_current_user_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeUserRepository repository;
  late ProfileController controller;

  setUp(() {
    repository = FakeUserRepository();
    controller = ProfileController(
        getCurrentUserUseCase: GetCurrentUserUseCase(repository));
  });

  test('loads the account', () async {
    repository.onGetCurrentUser = () async => fullAccount;

    await controller.load();

    expect(controller.account.value, same(fullAccount));
    expect(controller.error.value, isNull);
    expect(controller.isLoading.value, isFalse);
  });

  test('shows an error, then Retry loads', () async {
    repository.onGetCurrentUser =
        () async => throw const ApiException(message: 'offline');

    await controller.load();

    expect(controller.account.value, isNull);
    expect(controller.error.value, AppStrings.connectionProblem);

    repository.onGetCurrentUser = () async => fullAccount;
    await controller.retry();

    expect(controller.account.value, same(fullAccount));
    expect(controller.error.value, isNull);
  });

  test('replaceAccount shows the edited account', () {
    controller.replaceAccount(emptyAccount);

    expect(controller.account.value, same(emptyAccount));
  });
}

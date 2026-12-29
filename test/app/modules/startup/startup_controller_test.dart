import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/startup/controllers/startup_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/get_current_user_usecase.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/fakes.dart';
import '../user/fakes.dart';

void main() {
  late FakeSessionStorage session;
  late FakeUserRepository repository;
  late List<String> goTo;
  late List<String> showOnly;
  late int linksReleased;
  Object? lastArguments;
  late StartupController controller;

  setUp(() {
    session = FakeSessionStorage(accessToken: 'a', refreshToken: 'r');
    repository = FakeUserRepository();
    goTo = [];
    showOnly = [];
    linksReleased = 0;
    controller = StartupController(
      session: session,
      getCurrentUserUseCase: GetCurrentUserUseCase(repository),
      markLinksReady: () => linksReleased++,
      goTo: (route, [arguments]) {
        goTo.add(route);
        lastArguments = arguments;
      },
      showOnlyRoute: showOnly.add,
    );
  });

  test('no saved session → Sign In, without asking the server', () async {
    session.accessToken = null;

    await controller.check();

    expect(goTo, [Routes.LOGIN]);
    expect(repository.getCurrentUserCalls, 0);
    expect(linksReleased, 1);
  });

  test('verified but not onboarded → Onboarding', () async {
    repository.onGetCurrentUser = () async => verifiedNotOnboarded;

    await controller.check();

    expect(goTo, [Routes.ONBOARDING]);
    expect(linksReleased, 1);
  });

  test('email not verified → Verify email, with the address', () async {
    repository.onGetCurrentUser = () async => emptyAccount; // unverified

    await controller.check();

    expect(goTo, [Routes.EMAIL_NOT_VERIFIED]);
    expect(lastArguments, emptyAccount.email);
  });

  test('onboarded → Home', () async {
    repository.onGetCurrentUser = () async => fullAccount;

    await controller.check();

    expect(goTo, [Routes.HOME]);
  });

  test('session ended → Sign In, no second message', () async {
    repository.onGetCurrentUser = () async => throw const ApiException(
        message: 'session', statusCode: 401, code: 'AUTH_SESSION_INVALID');

    await controller.check();

    expect(showOnly, [Routes.LOGIN]);
    expect(goTo, isEmpty);
    expect(session.accessToken, isNull);
    expect(controller.status.value, StartupStatus.checking);
  });

  test('no connection → Retry state; Retry then goes on', () async {
    repository.onGetCurrentUser =
        () async => throw const ApiException(message: 'offline');

    await controller.check();

    expect(controller.status.value, StartupStatus.unreachable);
    expect(controller.errorMessage.value, AppStrings.connectionProblem);
    expect(goTo, isEmpty);
    expect(linksReleased, 1);

    repository.onGetCurrentUser = () async => fullAccount;
    await controller.retry();

    expect(goTo, [Routes.HOME]);
    expect(linksReleased, 1, reason: 'links are released only once');
  });

  test('server error → Retry state with its message', () async {
    repository.onGetCurrentUser = () async =>
        throw const ApiException(message: 'Server error', statusCode: 503);

    await controller.check();

    expect(controller.status.value, StartupStatus.unreachable);
    expect(controller.errorMessage.value, 'Server error');
  });
}

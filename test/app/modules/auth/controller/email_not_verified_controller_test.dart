import 'dart:async';

import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/controller/email_not_verified_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/send_email_verification_usecase.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/get_current_user_usecase.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../user/fakes.dart';
import '../fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeUserRepository users;
  late FakeSessionStorage session;
  late List<String> routes;
  late List<String> infos;
  late List<String> errors;
  late List<String> tokensSent;
  late EmailNotVerifiedController controller;

  setUp(() {
    auth = FakeAuthRepository();
    users = FakeUserRepository();
    session = FakeSessionStorage(accessToken: 'tok', refreshToken: 'r');
    routes = [];
    infos = [];
    errors = [];
    tokensSent = [];
    auth.onSendVerification = (token) async => tokensSent.add(token);
    controller = EmailNotVerifiedController(
      email: 'new@example.com',
      sendEmailVerificationUseCase: SendEmailVerificationUseCase(auth),
      getCurrentUserUseCase: GetCurrentUserUseCase(users),
      session: session,
      goTo: routes.add,
      showInfo: infos.add,
      showError: errors.add,
    );
  });

  tearDown(() => controller.onClose());

  test('resend sends with the saved token and starts the countdown', () async {
    await controller.resend();

    expect(tokensSent, ['tok']);
    expect(infos, [AppStrings.verificationEmailSent]);
    expect(controller.secondsLeft.value, 60);
    expect(controller.canResend, isFalse);
  });

  test('resend is ignored during the countdown', () async {
    await controller.resend();
    await controller.resend();

    expect(tokensSent, hasLength(1));
  });

  test('rate limit: please wait, countdown started', () async {
    auth.onSendVerification = (_) async =>
        throw const AuthFailure(AuthFailureType.rateLimited, 'slow down');

    await controller.resend();

    expect(errors, [AppStrings.pleaseWaitBeforeResend]);
    expect(controller.secondsLeft.value, 60);
  });

  test('already verified: back to Startup', () async {
    auth.onSendVerification = (_) async => throw const AuthFailure(
        AuthFailureType.emailAlreadyVerified, 'already');

    await controller.resend();

    expect(routes, [Routes.STARTUP]);
  });

  test('a second tap while sending is ignored', () async {
    final pending = Completer<void>();
    auth.onSendVerification = (_) => pending.future;

    final first = controller.resend();
    await controller.resend();
    pending.complete();
    await first;

    expect(controller.secondsLeft.value, 60);
  });

  test("I've verified: still unverified shows a message", () async {
    users.onGetCurrentUser = () async => emptyAccount;

    await controller.checkAgain();

    expect(infos, [AppStrings.emailNotVerifiedYet]);
    expect(routes, isEmpty);
  });

  test("I've verified: verified goes back to Startup", () async {
    users.onGetCurrentUser = () async => verifiedNotOnboarded;

    await controller.checkAgain();

    expect(routes, [Routes.STARTUP]);
  });

  test("I've verified: offline shows the connection message", () async {
    users.onGetCurrentUser =
        () async => throw const ApiException(message: 'offline');

    await controller.checkAgain();

    expect(errors, [AppStrings.connectionProblem]);
  });
}

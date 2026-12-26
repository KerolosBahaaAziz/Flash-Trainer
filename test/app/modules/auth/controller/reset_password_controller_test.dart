import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/controller/reset_password_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/reset_password_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/confirm_password_reset_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late FakeSessionStorage session;
  late int signInCalls;
  late int forgotCalls;
  late List<ResetPasswordParams> sent;

  ResetPasswordController build({String? token = 'tok'}) {
    final controller = ResetPasswordController(
      confirmPasswordReset: ConfirmPasswordResetUseCase(repository),
      sessionStorage: session,
      token: token,
      goToSignIn: () => signInCalls++,
      goToForgotPassword: () => forgotCalls++,
    )..onInit();
    return controller;
  }

  void enter(ResetPasswordController c, String password, [String? confirm]) {
    c.newPasswordController.text = password;
    c.confirmPasswordController.text = confirm ?? password;
  }

  setUp(() {
    Get.testMode = true;
    repository = FakeAuthRepository();
    session = FakeSessionStorage(accessToken: 'saved');
    signInCalls = 0;
    forgotCalls = 0;
    sent = [];
    repository.onConfirmReset = (p) async => sent.add(p);
  });

  group('checks before sending', () {
    test('a password breaking the rule is not sent', () async {
      final c = build();
      enter(c, 'short1');
      await c.submit();

      expect(sent, isEmpty);
      expect(c.status.value, ResetPasswordStatus.editing);
      expect(c.message.value, AppStrings.passwordTooShort);
    });

    test('different entries are not sent', () async {
      final c = build();
      enter(c, 'abcdefg1', 'abcdefg2');
      await c.submit();

      expect(sent, isEmpty);
      expect(c.message.value, AppStrings.passwordsDoNotMatch);
    });
  });

  test('success clears the session and goes to Sign In', () async {
    final c = build();
    enter(c, 'abcdefg1');
    await c.submit();

    expect(sent.single.token, 'tok');
    expect(sent.single.newPassword, 'abcdefg1');
    expect(session.clearCalls, 1);
    expect(signInCalls, 1);
  });

  test('a weak password keeps the form open with the server reason', () async {
    repository.onConfirmReset = (_) async =>
        throw const AuthFailure(AuthFailureType.weakPassword, 'too weak');
    final c = build();
    enter(c, 'abcdefg1');
    await c.submit();

    expect(c.status.value, ResetPasswordStatus.editing);
    expect(c.message.value, 'too weak');
    expect(session.clearCalls, 0);
  });

  for (final type in [
    AuthFailureType.linkExpired,
    AuthFailureType.linkUsed,
    AuthFailureType.linkInvalid,
  ]) {
    test('${type.name} shows the link problem with Send a new link', () async {
      repository.onConfirmReset =
          (_) async => throw AuthFailure(type, 'server');
      final c = build();
      enter(c, 'abcdefg1');
      await c.submit();

      expect(c.status.value, ResetPasswordStatus.linkFailed);
      expect(c.linkFailure.value, type);

      c.sendNewLink();
      expect(forgotCalls, 1);
    });
  }

  test('no connection keeps the form open so the user can retry', () async {
    repository.onConfirmReset = (_) async =>
        throw const AuthFailure(AuthFailureType.network, 'offline');
    final c = build();
    enter(c, 'abcdefg1');
    await c.submit();

    expect(c.status.value, ResetPasswordStatus.editing);
    expect(c.message.value, AppStrings.connectionProblem);
  });

  test('a second submit while sending is ignored', () async {
    final c = build();
    enter(c, 'abcdefg1');
    await Future.wait([c.submit(), c.submit()]);

    expect(sent, hasLength(1));
  });

  test('without a token the link is invalid and nothing is sent', () async {
    final c = build(token: null);
    expect(c.status.value, ResetPasswordStatus.linkFailed);
    expect(c.linkFailure.value, AuthFailureType.linkInvalid);

    enter(c, 'abcdefg1');
    await c.submit();
    expect(sent, isEmpty);
  });
}

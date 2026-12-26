import 'package:flash_trainer_app_bloc/app/data/models/base_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/controller/forgot_password_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/forget_password_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late List<String> sentTo;
  late bool signInInStack;
  late List<String> backCalls;

  ForgotPasswordController build() => ForgotPasswordController(
        forgetPassword: ForgetPasswordUseCase(repository),
        isSignInInStack: () => signInInStack,
        popToSignIn: () => backCalls.add('until'),
        resetToSignIn: () => backCalls.add('offAll'),
        showError: (_) {},
      )..onInit();

  setUp(() {
    Get.testMode = true;
    repository = FakeAuthRepository();
    sentTo = [];
    signInInStack = true;
    backCalls = [];
    repository.onForgetPassword = (email) async {
      sentTo.add(email);
      return const BaseResponse(success: true);
    };
  });

  test('an invalid email is not sent', () async {
    final c = build();
    c.emailController.text = 'not-an-email';
    await c.submit();

    expect(sentTo, isEmpty);
    expect(c.status.value, ForgotPasswordStatus.editing);
  });

  test('success shows "check your email" on the same screen', () async {
    final c = build();
    c.emailController.text = '  user@example.com ';
    await c.submit();

    expect(sentTo, ['user@example.com']);
    expect(c.status.value, ForgotPasswordStatus.linkSent);
  });

  test('a failure returns to the form with the reason', () async {
    repository.onForgetPassword = (_) async => throw Exception('slow down');
    final c = build();
    c.emailController.text = 'user@example.com';
    await c.submit();

    expect(c.status.value, ForgotPasswordStatus.editing);
    expect(c.message.value, 'slow down');
  });

  test('a second submit while sending is ignored', () async {
    final c = build();
    c.emailController.text = 'user@example.com';
    await Future.wait([c.submit(), c.submit()]);

    expect(sentTo, hasLength(1));
  });

  test('Back to sign in returns to Sign In when it is underneath', () {
    build().backToSignIn();
    expect(backCalls, ['until']);
  });

  test('Back to sign in opens Sign In fresh when it is not underneath', () {
    signInInStack = false;
    build().backToSignIn();
    expect(backCalls, ['offAll']);
  });
}

import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/controller/verify_email_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/email_verification_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/confirm_email_verification_usecase.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/send_email_verification_usecase.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late FakeSessionStorage session;
  late List<(String, String)> destinations; // (route, message)
  late int verifyCalls;
  late int resendCalls;

  VerifyEmailController build({String? token = 'tok'}) => VerifyEmailController(
        confirmEmailVerification: ConfirmEmailVerificationUseCase(repository),
        sendEmailVerification: SendEmailVerificationUseCase(repository),
        sessionStorage: session,
        token: token,
        messageDelay: Duration.zero,
        goTo: (route, message) => destinations.add((route, message)),
      )..onInit();

  void verifyAnswers(EmailVerificationResult result) =>
      repository.onConfirmEmail = (_) async {
        verifyCalls++;
        return result;
      };

  void verifyFails(AuthFailureType type) =>
      repository.onConfirmEmail = (_) async {
        verifyCalls++;
        throw AuthFailure(type, 'server says ${type.name}');
      };

  void resendFails(AuthFailureType type) =>
      repository.onSendVerification = (_) async {
        resendCalls++;
        throw AuthFailure(type, 'server says ${type.name}');
      };

  const verifiedNow =
      EmailVerificationResult(isEmailVerified: true, alreadyVerified: false);
  const verifiedBefore =
      EmailVerificationResult(isEmailVerified: true, alreadyVerified: true);

  setUp(() {
    Get.testMode = true;
    repository = FakeAuthRepository();
    session = FakeSessionStorage(accessToken: 'saved');
    destinations = [];
    verifyCalls = 0;
    resendCalls = 0;
    repository.onSendVerification = (_) async => resendCalls++;
  });

  group('verified', () {
    test('signed in: Startup with "Email verified"', () async {
      verifyAnswers(verifiedNow);
      final c = build();
      await c.verify();

      expect(c.status.value, VerifyEmailStatus.verified);
      expect(destinations, [(Routes.STARTUP, AppStrings.emailVerified)]);
    });

    test('signed out: Sign In with "please sign in"', () async {
      session.accessToken = null;
      verifyAnswers(verifiedNow);
      final c = build();
      await c.verify();

      expect(
          destinations, [(Routes.LOGIN, AppStrings.emailVerifiedPleaseSignIn)]);
    });

    test('already verified is not an error', () async {
      session.accessToken = null;
      verifyAnswers(verifiedBefore);
      final c = build();
      await c.verify();

      expect(c.status.value, VerifyEmailStatus.alreadyVerified);
      expect(destinations, [(Routes.LOGIN, AppStrings.emailAlreadyVerified)]);
    });
  });

  group('link failure', () {
    test('signed in: Resend is offered', () async {
      verifyFails(AuthFailureType.linkExpired);
      final c = build();
      await c.verify();

      expect(c.status.value, VerifyEmailStatus.linkFailed);
      expect(c.canResend.value, isTrue);
      expect(c.linkFailureMessage, AppStrings.verifyLinkExpired);
      expect(destinations, isEmpty);
    });

    test('signed out: only Sign in is offered', () async {
      session.accessToken = null;
      verifyFails(AuthFailureType.linkInvalid);
      final c = build();
      await c.verify();

      expect(c.canResend.value, isFalse);
      expect(c.linkFailureMessage, AppStrings.verifyLinkInvalid);

      c.signIn();
      expect(destinations.single.$1, Routes.LOGIN);
    });

    test('missing token fails without calling the server', () async {
      final c = build(token: null);
      await c.verify();

      expect(verifyCalls, 0);
      expect(c.status.value, VerifyEmailStatus.linkFailed);
    });
  });

  group('resend', () {
    Future<VerifyEmailController> failedLink() async {
      verifyFails(AuthFailureType.linkExpired);
      final c = build();
      await c.verify();
      return c;
    }

    test('success shows the sent state', () async {
      final c = await failedLink();
      await c.resend();

      expect(resendCalls, 1);
      expect(c.status.value, VerifyEmailStatus.resent);
    });

    test('an expired sign-in removes Resend', () async {
      final c = await failedLink();
      resendFails(AuthFailureType.sessionExpired);
      await c.resend();

      expect(c.status.value, VerifyEmailStatus.linkFailed);
      expect(c.canResend.value, isFalse);
    });

    test('already verified goes to the verified destination', () async {
      final c = await failedLink();
      resendFails(AuthFailureType.emailAlreadyVerified);
      await c.resend();

      expect(c.status.value, VerifyEmailStatus.alreadyVerified);
      expect(destinations, [(Routes.STARTUP, AppStrings.emailAlreadyVerified)]);
    });

    test('rate limit keeps the link screen with a message', () async {
      final c = await failedLink();
      resendFails(AuthFailureType.rateLimited);
      await c.resend();

      expect(c.status.value, VerifyEmailStatus.linkFailed);
      expect(c.canResend.value, isTrue);
      expect(c.message.value, 'server says rateLimited');
    });
  });

  test('no connection shows Retry, which verifies again', () async {
    verifyFails(AuthFailureType.network);
    final c = build();
    await c.verify();

    expect(c.status.value, VerifyEmailStatus.error);
    expect(c.message.value, AppStrings.connectionProblem);

    verifyAnswers(verifiedNow);
    await c.verify();
    expect(verifyCalls, 2);
    expect(c.status.value, VerifyEmailStatus.verified);
  });
}

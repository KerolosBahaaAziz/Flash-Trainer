import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/providers/session_storage.dart';
import '../../../data/values/strings.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/route_navigation.dart';
import '../domain/entities/auth_failure.dart';
import '../domain/usecases/confirm_email_verification_usecase.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

/// data-model.md `VerifyEmailStatus`.
enum VerifyEmailStatus {
  verifying,
  verified,
  alreadyVerified,
  linkFailed,
  resending,
  resent,
  error,
}

/// Verify Email, opened by `flashtrainer://verify-email?token=…`.
class VerifyEmailController extends GetxController {
  VerifyEmailController({
    required this.confirmEmailVerification,
    required this.sendEmailVerification,
    required this.sessionStorage,
    required this.token,
    this.messageDelay = const Duration(milliseconds: 1200),
    void Function(String route, String message)? goTo,
  }) : _goTo = goTo ?? _defaultGoTo;

  final ConfirmEmailVerificationUseCase confirmEmailVerification;
  final SendEmailVerificationUseCase sendEmailVerification;
  final SessionStorage sessionStorage;

  /// From the link (route argument). Never log or display it.
  final String? token;

  /// How long the verified message stays before leaving the screen.
  final Duration messageDelay;

  /// Leaves the screen: clears history, opens [route], shows [message].
  final void Function(String route, String message) _goTo;

  final status = VerifyEmailStatus.verifying.obs;

  /// Set when [status] is [VerifyEmailStatus.linkFailed].
  final linkFailure = Rxn<AuthFailureType>();

  /// Whether Resend is offered (a session is saved on this phone).
  final canResend = false.obs;

  /// Extra text: the error in [VerifyEmailStatus.error], or why Resend failed.
  final message = RxnString();

  @override
  void onReady() {
    super.onReady();
    verify();
  }

  String get linkFailureMessage =>
      linkFailure.value == AuthFailureType.linkExpired
          ? AppStrings.verifyLinkExpired
          : AppStrings.verifyLinkInvalid;

  Future<void> verify() async {
    message.value = null;
    status.value = VerifyEmailStatus.verifying;

    final linkToken = token;
    if (linkToken == null || linkToken.isEmpty) {
      await _showLinkFailure(AuthFailureType.linkInvalid);
      return;
    }

    try {
      final result = await confirmEmailVerification(linkToken);
      await _finish(alreadyVerified: result.alreadyVerified);
    } on AuthFailure catch (failure) {
      switch (failure.type) {
        case AuthFailureType.linkExpired:
        case AuthFailureType.linkInvalid:
        case AuthFailureType.linkUsed:
          await _showLinkFailure(failure.type);
        case AuthFailureType.network:
          _showError(AppStrings.connectionProblem);
        default:
          _showError(failure.message);
      }
    } catch (e) {
      debugPrint('[AUTH] verify email failed: $e');
      _showError('Something went wrong. Please try again.');
    }
  }

  Future<void> resend() async {
    if (status.value != VerifyEmailStatus.linkFailed || !canResend.value) {
      return;
    }
    message.value = null;

    final accessToken = await sessionStorage.readAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      canResend.value = false;
      return;
    }

    status.value = VerifyEmailStatus.resending;
    try {
      await sendEmailVerification(accessToken: accessToken);
      status.value = VerifyEmailStatus.resent;
    } on AuthFailure catch (failure) {
      switch (failure.type) {
        case AuthFailureType.emailAlreadyVerified:
          await _finish(alreadyVerified: true);
        case AuthFailureType.sessionExpired:
          canResend.value = false;
          status.value = VerifyEmailStatus.linkFailed;
        case AuthFailureType.network:
          message.value = AppStrings.connectionProblem;
          status.value = VerifyEmailStatus.linkFailed;
        default:
          message.value = failure.message;
          status.value = VerifyEmailStatus.linkFailed;
      }
    } catch (e) {
      debugPrint('[AUTH] resend verification failed: $e');
      message.value = 'Something went wrong. Please try again.';
      status.value = VerifyEmailStatus.linkFailed;
    }
  }

  void signIn() => _goTo(Routes.LOGIN, '');

  Future<void> _finish({required bool alreadyVerified}) async {
    status.value = alreadyVerified
        ? VerifyEmailStatus.alreadyVerified
        : VerifyEmailStatus.verified;
    final signedIn = await _hasSession();
    await Future<void>.delayed(messageDelay);

    // Signed in: Startup picks Onboarding or Home for this account.
    if (alreadyVerified) {
      _goTo(signedIn ? Routes.STARTUP : Routes.LOGIN,
          AppStrings.emailAlreadyVerified);
    } else if (signedIn) {
      _goTo(Routes.STARTUP, AppStrings.emailVerified);
    } else {
      _goTo(Routes.LOGIN, AppStrings.emailVerifiedPleaseSignIn);
    }
  }

  Future<void> _showLinkFailure(AuthFailureType type) async {
    linkFailure.value = type;
    canResend.value = await _hasSession();
    status.value = VerifyEmailStatus.linkFailed;
  }

  void _showError(String text) {
    message.value = text;
    status.value = VerifyEmailStatus.error;
  }

  Future<bool> _hasSession() async {
    try {
      return await sessionStorage.hasSession();
    } catch (_) {
      return false;
    }
  }

  static void _defaultGoTo(String route, String message) {
    showOnly(route);
    if (message.isNotEmpty) AppErrorMsg.toastSuccess(msg: message);
  }
}

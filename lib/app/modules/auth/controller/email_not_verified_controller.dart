import 'dart:async';

import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/network/api_exception.dart';
import '../../../data/providers/session_storage.dart';
import '../../../data/values/strings.dart';
import '../../../routes/app_pages.dart';
import '../../user/domain/usecases/get_current_user_usecase.dart';
import '../domain/entities/auth_failure.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

/// "Verify your email": shown instead of Onboarding or Home until the member
/// has opened the link from the verification email.
///
/// Everything that lets the member in again goes back to Startup, which
/// checks the account and picks the next screen.
class EmailNotVerifiedController extends GetxController {
  EmailNotVerifiedController({
    required this.email,
    required this.sendEmailVerificationUseCase,
    required this.getCurrentUserUseCase,
    required this.session,
    this.cooldown = const Duration(seconds: 60),
    void Function(String route)? goTo,
    void Function(String message)? showInfo,
    void Function(String message)? showError,
  })  : _goTo = goTo ?? ((route) => Get.offAllNamed(route)),
        _showInfo = showInfo ?? ((msg) => AppErrorMsg.toastInfo(msg: msg)),
        _showError = showError ?? ((msg) => AppErrorMsg.toastError(msg: msg));

  /// The address the link was sent to.
  final String email;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final SessionStorage session;

  /// How long Resend stays disabled after an email was sent (the backend
  /// allows one per minute).
  final Duration cooldown;
  final void Function(String route) _goTo;
  final void Function(String message) _showInfo;
  final void Function(String message) _showError;

  final isSending = false.obs;
  final isChecking = false.obs;

  /// Seconds until Resend can be used again; 0 = available.
  final secondsLeft = 0.obs;
  Timer? _timer;

  bool get canResend => !isSending.value && secondsLeft.value == 0;

  Future<void> resend() async {
    if (!canResend) return;
    isSending.value = true;
    try {
      final token = await session.readAccessToken();
      if (token == null || token.isEmpty) {
        _goTo(Routes.STARTUP);
        return;
      }
      await sendEmailVerificationUseCase(accessToken: token);
      _showInfo(AppStrings.verificationEmailSent);
      _startCooldown();
    } on AuthFailure catch (failure) {
      switch (failure.type) {
        case AuthFailureType.emailAlreadyVerified:
        case AuthFailureType.sessionExpired:
          _goTo(Routes.STARTUP);
        case AuthFailureType.rateLimited:
          _showError(AppStrings.pleaseWaitBeforeResend);
          _startCooldown();
        default:
          _showError(failure.message);
      }
    } catch (_) {
      _showError(AppStrings.connectionProblem);
    } finally {
      isSending.value = false;
    }
  }

  /// "I've verified my email": asks the server again.
  Future<void> checkAgain() async {
    if (isChecking.value) return;
    isChecking.value = true;
    try {
      final account = await getCurrentUserUseCase();
      if (account.isEmailVerified) {
        _goTo(Routes.STARTUP);
      } else {
        _showInfo(AppStrings.emailNotVerifiedYet);
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        _goTo(Routes.STARTUP);
      } else {
        _showError(error.statusCode == null
            ? AppStrings.connectionProblem
            : error.message);
      }
    } catch (_) {
      _showError(AppStrings.connectionProblem);
    } finally {
      isChecking.value = false;
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    secondsLeft.value = cooldown.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        timer.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}

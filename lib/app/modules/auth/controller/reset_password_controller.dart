import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/providers/session_storage.dart';
import '../../../data/validators/password_rules.dart';
import '../../../data/values/strings.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/route_navigation.dart';
import '../domain/entities/auth_failure.dart';
import '../domain/entities/reset_password_params.dart';
import '../domain/usecases/confirm_password_reset_usecase.dart';
import 'forgot_password_controller.dart';

/// data-model.md `ResetPasswordStatus`.
enum ResetPasswordStatus { editing, submitting, linkFailed }

/// Set New Password, opened by `flashtrainer://reset-password?token=…`.
class ResetPasswordController extends GetxController {
  ResetPasswordController({
    required this.confirmPasswordReset,
    required this.sessionStorage,
    required this.token,
    void Function()? goToSignIn,
    void Function()? goToForgotPassword,
  })  : _goToSignIn = goToSignIn ?? _defaultGoToSignIn,
        _goToForgotPassword = goToForgotPassword ?? _defaultGoToForgotPassword;

  final ConfirmPasswordResetUseCase confirmPasswordReset;
  final SessionStorage sessionStorage;

  /// From the link (route argument). Never log or display it.
  final String? token;

  final void Function() _goToSignIn;
  final void Function() _goToForgotPassword;

  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final status = ResetPasswordStatus.editing.obs;

  /// Set when [status] is [ResetPasswordStatus.linkFailed].
  final linkFailure = Rxn<AuthFailureType>();

  /// A problem to show under the form while [status] is editing.
  final message = RxnString();

  final isNewPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;

  void toggleNewPasswordVisibility() =>
      isNewPasswordVisible.value = !isNewPasswordVisible.value;

  void toggleConfirmPasswordVisibility() =>
      isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;

  @override
  void onInit() {
    super.onInit();
    if (token == null || token!.isEmpty) {
      _showLinkFailure(AuthFailureType.linkInvalid);
    }
  }

  @override
  void onClose() {
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  String get linkFailureMessage => switch (linkFailure.value) {
        AuthFailureType.linkExpired => AppStrings.resetLinkExpired,
        AuthFailureType.linkUsed => AppStrings.resetLinkUsed,
        _ => AppStrings.resetLinkInvalid,
      };

  Future<void> submit() async {
    if (status.value != ResetPasswordStatus.editing) return;

    final newPassword = newPasswordController.text;
    final confirmation = confirmPasswordController.text;

    final violation = checkPassword(newPassword);
    if (violation != null) {
      message.value = _ruleMessage(violation);
      return;
    }
    if (newPassword != confirmation) {
      message.value = AppStrings.passwordsDoNotMatch;
      return;
    }

    message.value = null;
    status.value = ResetPasswordStatus.submitting;

    try {
      await confirmPasswordReset(
        ResetPasswordParams(
          token: token!,
          newPassword: newPassword,
          newPasswordConfirmation: confirmation,
        ),
      );
    } on AuthFailure catch (failure) {
      _onFailure(failure);
      return;
    } catch (e, st) {
      debugPrint('[AUTH] reset password failed: $e\n$st');
      _onFailure(const AuthFailure(
        AuthFailureType.unknown,
        'Something went wrong. Please try again.',
      ));
      return;
    }

    // Every device was signed out by the backend; forget this one's session.
    try {
      await sessionStorage.clear();
    } catch (e) {
      debugPrint('[AUTH] could not clear the saved session: $e');
    }
    _goToSignIn();
  }

  void sendNewLink() => _goToForgotPassword();

  void _onFailure(AuthFailure failure) {
    switch (failure.type) {
      case AuthFailureType.linkExpired:
      case AuthFailureType.linkUsed:
      case AuthFailureType.linkInvalid:
        _showLinkFailure(failure.type);
      case AuthFailureType.network:
        _backToEditing(AppStrings.connectionProblem);
      default:
        // Weak password, rate limit, anything else: the server's reason;
        // the link is still usable.
        _backToEditing(failure.message);
    }
  }

  void _showLinkFailure(AuthFailureType type) {
    linkFailure.value = type;
    status.value = ResetPasswordStatus.linkFailed;
  }

  void _backToEditing(String reason) {
    message.value = reason;
    status.value = ResetPasswordStatus.editing;
  }

  static String _ruleMessage(PasswordRuleViolation violation) =>
      switch (violation) {
        PasswordRuleViolation.tooShort => AppStrings.passwordTooShort,
        PasswordRuleViolation.tooLong => AppStrings.passwordTooLong,
        PasswordRuleViolation.noLetter => AppStrings.passwordNeedsLetter,
        PasswordRuleViolation.noNumber => AppStrings.passwordNeedsNumber,
      };

  static void _defaultGoToSignIn() {
    showOnly(Routes.LOGIN);
    AppErrorMsg.toastSuccess(msg: AppStrings.passwordChanged);
  }

  /// Forgot Password replaces this screen, or, if it is already underneath
  /// (Sign In → Forgot Password → email link), goes back to it: a second copy
  /// would share its controller (see `showOnly`).
  static void _defaultGoToForgotPassword() {
    if (isInStack(Routes.FORGET_PASSWORD)) {
      Get.until((route) => route.settings.name == Routes.FORGET_PASSWORD);
      if (Get.isRegistered<ForgotPasswordController>()) {
        Get.find<ForgotPasswordController>().startOver();
      }
    } else {
      Get.offNamed(Routes.FORGET_PASSWORD);
    }
  }
}

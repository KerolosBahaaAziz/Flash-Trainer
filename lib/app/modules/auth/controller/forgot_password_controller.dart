import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/route_navigation.dart';
import '../domain/usecases/forget_password_usecase.dart';

/// data-model.md `ForgotPasswordStatus`.
enum ForgotPasswordStatus { editing, sending, linkSent }

/// Forgot Password: asks the backend to email a reset link.
class ForgotPasswordController extends GetxController {
  ForgotPasswordController({
    required this.forgetPassword,
    bool Function()? isSignInInStack,
    void Function()? popToSignIn,
    void Function()? resetToSignIn,
    void Function(String message)? showError,
  })  : _isSignInInStack = isSignInInStack ?? (() => isInStack(Routes.LOGIN)),
        _popToSignIn = popToSignIn ??
            (() => Get.until((route) => route.settings.name == Routes.LOGIN)),
        _resetToSignIn = resetToSignIn ?? (() => Get.offAllNamed(Routes.LOGIN)),
        _showError =
            showError ?? ((message) => AppErrorMsg.toastError(msg: message));

  final ForgetPasswordUseCase forgetPassword;

  final bool Function() _isSignInInStack;
  final void Function() _popToSignIn;
  final void Function() _resetToSignIn;
  final void Function(String message) _showError;

  final emailController = TextEditingController();

  final status = ForgotPasswordStatus.editing.obs;

  /// Why the last request failed, shown under the form.
  final message = RxnString();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  Future<void> submit() async {
    if (status.value != ForgotPasswordStatus.editing) return;

    final email = emailController.text.trim();
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      _showError('Please enter a valid email address');
      return;
    }

    message.value = null;
    status.value = ForgotPasswordStatus.sending;
    try {
      // The backend answers the same whether or not the email has an
      // account, so success only means "sent if it exists".
      await forgetPassword(email);
      status.value = ForgotPasswordStatus.linkSent;
    } catch (e) {
      debugPrint('[AUTH] forget password failed: $e');
      message.value = e.toString().replaceFirst('Exception: ', '');
      status.value = ForgotPasswordStatus.editing;
    }
  }

  /// Shows the email form again (keeps the typed email). Used when a reset
  /// link's "Send a new link" returns to this screen.
  void startOver() {
    message.value = null;
    status.value = ForgotPasswordStatus.editing;
  }

  /// Back to Sign In: return to it if it is underneath, otherwise open it
  /// fresh (Forgot Password can be reached from a reset link over Home).
  void backToSignIn() {
    if (_isSignInInStack()) {
      _popToSignIn();
    } else {
      _resetToSignIn();
    }
  }
}

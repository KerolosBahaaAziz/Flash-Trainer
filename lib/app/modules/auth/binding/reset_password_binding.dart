import 'package:get/get.dart';

import '../../../data/providers/session_storage.dart';
import '../controller/reset_password_controller.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/confirm_password_reset_usecase.dart';

/// Set New Password. Used together with [AuthBinding], which provides the
/// repository and [SessionStorage]. The controller is route-scoped (no
/// `fenix`) so every link gets a fresh screen.
class ResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ConfirmPasswordResetUseCase>()) {
      Get.lazyPut<ConfirmPasswordResetUseCase>(
        () => ConfirmPasswordResetUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<ResetPasswordController>(() {
      // The route argument is the token from the link.
      final arguments = Get.arguments;
      return ResetPasswordController(
        confirmPasswordReset: Get.find<ConfirmPasswordResetUseCase>(),
        sessionStorage: Get.find<SessionStorage>(),
        token: arguments is String ? arguments : null,
      );
    });
  }
}

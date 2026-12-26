import 'package:get/get.dart';

import '../controller/forgot_password_controller.dart';
import '../domain/usecases/forget_password_usecase.dart';

/// Forgot Password. Used together with [AuthBinding], which provides
/// [ForgetPasswordUseCase]. Route-scoped (no `fenix`): every visit starts on
/// a fresh form.
class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ForgotPasswordController>(
      () => ForgotPasswordController(
        forgetPassword: Get.find<ForgetPasswordUseCase>(),
      ),
    );
  }
}

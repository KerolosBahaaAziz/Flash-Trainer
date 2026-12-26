import 'package:get/get.dart';

import '../../../data/providers/session_storage.dart';
import '../controller/verify_email_controller.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/confirm_email_verification_usecase.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

/// Verify Email. Used together with [AuthBinding], which provides the
/// repository, [SendEmailVerificationUseCase] and [SessionStorage]. The
/// controller is route-scoped (no `fenix`) so every link gets a fresh screen.
class VerifyEmailBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ConfirmEmailVerificationUseCase>()) {
      Get.lazyPut<ConfirmEmailVerificationUseCase>(
        () => ConfirmEmailVerificationUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<VerifyEmailController>(() {
      // The route argument is the token from the link.
      final arguments = Get.arguments;
      return VerifyEmailController(
        confirmEmailVerification: Get.find<ConfirmEmailVerificationUseCase>(),
        sendEmailVerification: Get.find<SendEmailVerificationUseCase>(),
        sessionStorage: Get.find<SessionStorage>(),
        token: arguments is String ? arguments : null,
      );
    });
  }
}

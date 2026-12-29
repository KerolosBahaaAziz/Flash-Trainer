import 'package:get/get.dart';

import '../../../data/providers/session_storage.dart';
import '../../user/domain/usecases/get_current_user_usecase.dart';
import '../controller/email_not_verified_controller.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

/// Use after [AuthBinding] and [UserBinding]. Open the route with the
/// member's email as `arguments`.
class EmailNotVerifiedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EmailNotVerifiedController>(
      () => EmailNotVerifiedController(
        email: Get.arguments is String ? Get.arguments as String : '',
        sendEmailVerificationUseCase: Get.find<SendEmailVerificationUseCase>(),
        getCurrentUserUseCase: Get.find<GetCurrentUserUseCase>(),
        session: Get.find<SessionStorage>(),
      ),
    );
  }
}

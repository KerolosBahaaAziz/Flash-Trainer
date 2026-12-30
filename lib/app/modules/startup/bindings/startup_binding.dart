import 'package:get/get.dart';

import '../../../data/providers/session_storage.dart';
import '../../../data/services/deep_link_service.dart';
import '../../user/domain/usecases/get_current_user_usecase.dart';
import '../controllers/startup_controller.dart';

/// Use with [UserBinding] before it: `[UserBinding(), StartupBinding()]`.
class StartupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StartupController>(
      () => StartupController(
        session: Get.find<SessionStorage>(),
        getCurrentUserUseCase: Get.find<GetCurrentUserUseCase>(),
        markLinksReady: () {
          if (Get.isRegistered<DeepLinkService>()) {
            Get.find<DeepLinkService>().markAppReady();
          }
        },
      ),
    );
  }
}

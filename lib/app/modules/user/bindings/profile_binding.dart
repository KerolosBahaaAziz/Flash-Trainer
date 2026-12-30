import 'package:get/get.dart';

import '../controllers/profile_controller.dart';
import '../domain/usecases/get_current_user_usecase.dart';

/// Use with [UserBinding] before it: `[..., UserBinding(), ProfileBinding()]`.
class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        getCurrentUserUseCase: Get.find<GetCurrentUserUseCase>(),
      ),
    );
  }
}

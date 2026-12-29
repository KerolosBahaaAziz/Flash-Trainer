import 'package:get/get.dart';

import '../controllers/edit_profile_controller.dart';
import '../domain/entities/user_account.dart';
import '../domain/usecases/update_profile_usecase.dart';

/// Use with [UserBinding] before it. Open the route with the current
/// [UserAccount] as `arguments`.
class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<EditProfileController>(
      () => EditProfileController(
        updateProfileUseCase: Get.find<UpdateProfileUseCase>(),
        original: Get.arguments as UserAccount,
      ),
    );
  }
}

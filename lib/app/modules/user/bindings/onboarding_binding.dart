import 'package:get/get.dart';

import '../controllers/onboarding_controller.dart';
import '../domain/usecases/complete_onboarding_usecase.dart';

/// Use with [UserBinding] before it: `[UserBinding(), OnboardingBinding()]`.
class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        completeOnboardingUseCase: Get.find<CompleteOnboardingUseCase>(),
      ),
    );
  }
}

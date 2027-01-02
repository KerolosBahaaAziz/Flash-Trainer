import 'package:get/get.dart';

import '../../../data/network/dio_client.dart';
import '../../../data/providers/session_storage.dart';
import '../data/datasources/user_remote_datasource.dart';
import '../data/repositories/user_repository_impl.dart';
import '../domain/repositories/user_repository.dart';
import '../domain/usecases/complete_onboarding_usecase.dart';
import '../domain/usecases/get_current_user_usecase.dart';
import '../domain/usecases/update_profile_usecase.dart';

/// The Users API data path and use cases, shared by the Startup, Onboarding,
/// Profile and Edit profile routes. Screen controllers come from each route's
/// own binding.
class UserBinding extends Bindings {
  @override
  void dependencies() {
    // Normally registered once in main.dart (with session renewal).
    if (!Get.isRegistered<DioClient>()) {
      Get.lazyPut<DioClient>(() => DioClient(), fenix: true);
    }
    if (!Get.isRegistered<SessionStorage>()) {
      Get.lazyPut<SessionStorage>(() => SessionStorage(), fenix: true);
    }

    Get.lazyPut<UserRemoteDataSource>(
      () => UserRemoteDataSource(
        client: Get.find<DioClient>(),
        session: Get.find<SessionStorage>(),
      ),
      fenix: true,
    );

    Get.lazyPut<UserRepository>(
      () => UserRepositoryImpl(
          remoteDataSource: Get.find<UserRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(Get.find<UserRepository>()),
      fenix: true,
    );
    Get.lazyPut<CompleteOnboardingUseCase>(
      () => CompleteOnboardingUseCase(Get.find<UserRepository>()),
      fenix: true,
    );
    Get.lazyPut<UpdateProfileUseCase>(
      () => UpdateProfileUseCase(Get.find<UserRepository>()),
      fenix: true,
    );
  }
}

import 'package:get/get.dart';

import '../../../data/network/dio_client.dart';
import '../controller/auth_controller.dart';
import '../../auth/data/datasources/auth_remote_datasource.dart';
import '../../auth/data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/logout_usecase.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DioClient>(() => DioClient());

    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(client: Get.find<DioClient>()),
    );

    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: Get.find<AuthRemoteDataSource>(),
      ),
    );

    Get.lazyPut<LogoutUseCase>(
      () => LogoutUseCase(Get.find<AuthRepository>()),
    );

    Get.lazyPut<AuthController>(
      () => AuthController(logoutUseCase: Get.find<LogoutUseCase>()),
    );
  }
}

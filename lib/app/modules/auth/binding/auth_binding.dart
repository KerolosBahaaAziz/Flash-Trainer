import 'package:get/get.dart';

import '../../../data/network/dio_client.dart';
import '../../../data/providers/session_storage.dart';
import '../controller/auth_controller.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/change_password_usecase.dart';
import '../domain/usecases/forget_password_usecase.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../domain/usecases/send_email_verification_usecase.dart';
import '../domain/usecases/delete_account_usecase.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Network
    if (!Get.isRegistered<DioClient>()) {
      Get.lazyPut<DioClient>(() => DioClient(), fenix: true);
    }

    // Saved session (secure storage)
    if (!Get.isRegistered<SessionStorage>()) {
      Get.lazyPut<SessionStorage>(() => SessionStorage(), fenix: true);
    }

    // Data Source
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(
        client: Get.find<DioClient>(),
      ),
      fenix: true,
    );

    // Repository
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: Get.find<AuthRemoteDataSource>(),
      ),
      fenix: true,
    );

    // Use Cases
    Get.lazyPut<LogoutUseCase>(
      () => LogoutUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );

    Get.lazyPut<RegisterUseCase>(
      () => RegisterUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );

    Get.lazyPut<LoginUseCase>(
      () => LoginUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );

    Get.lazyPut<ForgetPasswordUseCase>(
      () => ForgetPasswordUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );

    Get.lazyPut<ChangePasswordUseCase>(
      () => ChangePasswordUseCase(Get.find<AuthRepository>()),
      fenix: true,
    );

    Get.lazyPut<SendEmailVerificationUseCase>(
      () => SendEmailVerificationUseCase(
        Get.find<AuthRepository>(),
      ),
      fenix: true,
    );

    Get.lazyPut<DeleteAccountUseCase>(
      () => DeleteAccountUseCase(
        Get.find<AuthRepository>(),
      ),
      fenix: true,
    );

    // Controller: one for the whole app, never deleted. Sign In, Register,
    // Profile and Verify email all share it; if GetX deleted it when one of
    // those routes went away, the next screen's text fields would be left
    // with disposed controllers (GetX deletes whatever instance is
    // registered at that moment). Sign-out clears the fields instead.
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(
        AuthController(
            logoutUseCase: Get.find<LogoutUseCase>(),
            registerUseCase: Get.find<RegisterUseCase>(),
            loginUseCase: Get.find<LoginUseCase>(),
            changePasswordUseCase: Get.find<ChangePasswordUseCase>(),
            sendEmailVerificationUseCase:
                Get.find<SendEmailVerificationUseCase>(),
            deleteAccountUseCase: Get.find<DeleteAccountUseCase>()),
        permanent: true,
      );
    }
  }
}

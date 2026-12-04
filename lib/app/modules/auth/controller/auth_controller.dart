import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../domain/usecases/logout_usecase.dart';
//import '../../../routes/app_routes.dart';

class AuthController extends GetxController {
  AuthController({
    required this.logoutUseCase,
    FlutterSecureStorage? secureStorage,
  }) : secureStorage = secureStorage ?? const FlutterSecureStorage();

  final LogoutUseCase logoutUseCase;
  final FlutterSecureStorage secureStorage;

  final isLoggingOut = false.obs;

  Future<void> logout() async {
    if (isLoggingOut.value) return;

    isLoggingOut.value = true;

    try {
      // 1. Get refresh token
      final refreshToken = await secureStorage.read(
        key: 'refreshToken',
      );

      // 2. Try remote logout
      try {
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await logoutUseCase(refreshToken);
        }
      } catch (_) {
        // Network failure is acceptable.
        // Continue with local logout.
      }

      // 3. Delete local tokens
      try {
        await secureStorage.delete(key: 'accessToken');
        await secureStorage.delete(key: 'refreshToken');
      } catch (e) {
        // Do not navigate if token deletion fails.
        Get.snackbar(
          'Logout Failed',
          'Unable to clear session. Please try again.',
        );

        return;
      }

      // 4. Navigate only after successful deletion
      Get.offAllNamed(Routes.LOGIN);

    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
      );
    } finally {
      // 5. Allow another logout attempt
      isLoggingOut.value = false;
    }
  }
}

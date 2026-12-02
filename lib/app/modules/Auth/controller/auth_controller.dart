import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../domain/usecases/logout_usecase.dart';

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
      final refreshToken = await secureStorage.read(key: 'refreshToken');
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await logoutUseCase(refreshToken);
      }
    } catch (_) {
      // Logout should still clear local session if the device is offline.
    } finally {
      await secureStorage.delete(key: 'accessToken');
      await secureStorage.delete(key: 'refreshToken');
      isLoggingOut.value = false;
      Get.offAllNamed('/login'); // Change to your actual login route if needed.
    }
  }
}

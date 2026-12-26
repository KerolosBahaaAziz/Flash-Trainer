import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../routes/app_pages.dart';
import '../domain/entities/change_password_params.dart';
import '../domain/entities/login_params.dart';
import '../domain/entities/register_params.dart';
import '../domain/usecases/change_password_usecase.dart';
import '../domain/usecases/delete_account_usecase.dart';
import '../domain/usecases/forget_password_usecase.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

class AuthController extends GetxController {
  AuthController({
    required this.logoutUseCase,
    required this.registerUseCase,
    required this.loginUseCase,
    required this.forgetPasswordUseCase,
    required this.changePasswordUseCase,
    required this.deleteAccountUseCase,
    required this.sendEmailVerificationUseCase,
    FlutterSecureStorage? secureStorage,
  }) : secureStorage = secureStorage ?? const FlutterSecureStorage();

  final LogoutUseCase logoutUseCase;
  final RegisterUseCase registerUseCase;
  final LoginUseCase loginUseCase;
  final ForgetPasswordUseCase forgetPasswordUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final FlutterSecureStorage secureStorage;

  final isLoggingOut = false.obs;
  final isRegistering = false.obs;
  final isLoggingIn = false.obs;
  final isSendingForgetPassword = false.obs;
  final isChangingPassword = false.obs;
  final isDeletingAccount = false.obs;

  // Form Controllers for Registration
  final fullNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();

  // Form Controllers for Login
  final loginIdentifierController = TextEditingController();
  final loginPasswordController = TextEditingController();

  // Form Controller for Forget Password
  final forgetPasswordEmailController = TextEditingController();

  // Form Controllers for Change Password
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmNewPasswordController = TextEditingController();

  // Password Visibility State
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final isLoginPasswordVisible = false.obs;
  final isCurrentPasswordVisible = false.obs;
  final isNewPasswordVisible = false.obs;
  final isConfirmNewPasswordVisible = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void toggleLoginPasswordVisibility() {
    isLoginPasswordVisible.value = !isLoginPasswordVisible.value;
  }

  void toggleCurrentPasswordVisibility() {
    isCurrentPasswordVisible.value = !isCurrentPasswordVisible.value;
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmNewPasswordVisibility() {
    isConfirmNewPasswordVisible.value = !isConfirmNewPasswordVisible.value;
  }

  @override
  void onClose() {
    fullNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    loginIdentifierController.dispose();
    loginPasswordController.dispose();
    forgetPasswordEmailController.dispose();
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.onClose();
  }

  (String deviceOs, String deviceName) _getDeviceInfo() {
    String deviceOs = 'Unknown';
    String deviceName = 'Device';

    if (!kIsWeb) {
      if (Platform.isAndroid) {
        deviceOs = 'Android';
        deviceName = 'Android Device';
      } else if (Platform.isIOS) {
        deviceOs = 'iOS';
        deviceName = 'iPhone/iPad';
      } else if (Platform.isMacOS) {
        deviceOs = 'macOS';
        deviceName = 'Mac';
      } else if (Platform.isWindows) {
        deviceOs = 'Windows';
        deviceName = 'Windows PC';
      } else if (Platform.isLinux) {
        deviceOs = 'Linux';
        deviceName = 'Linux PC';
      }
    } else {
      deviceOs = 'Web';
      deviceName = 'Web Browser';
    }
    return (deviceOs, deviceName);
  }

  // MARK: Change Password Action from UI

  Future<void> onChangePasswordPressed() async {
    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;
    final confirmNewPassword = confirmNewPasswordController.text;

    if (currentPassword.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your current password');
      return;
    }
    if (newPassword.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter a new password');
      return;
    }
    if (newPassword.length < 6) {
      AppErrorMsg.toastError(msg: 'New password must be at least 6 characters');
      return;
    }
    if (newPassword != confirmNewPassword) {
      AppErrorMsg.toastError(msg: 'New passwords do not match');
      return;
    }

    final params = ChangePasswordParams(
      currentPassword: currentPassword,
      newPassword: newPassword,
      newPasswordConfirmation: confirmNewPassword,
    );

    await changePassword(params);
  }

  // MARK: Change Password API Call

  Future<void> changePassword(ChangePasswordParams params) async {
    if (isChangingPassword.value) return;

    isChangingPassword.value = true;

    try {
      final response = await changePasswordUseCase(params);

      final message = (response.data is Map && response.data['message'] != null)
          ? response.data['message'].toString()
          : 'Password changed successfully!';

      AppErrorMsg.toastSuccess(msg: message);
      currentPasswordController.clear();
      newPasswordController.clear();
      confirmNewPasswordController.clear();
      Get.back();
    } catch (e) {
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isChangingPassword.value = false;
    }
  }

  // MARK: Delete Account API Call

  Future<void> deleteAccount(String password) async {
    if (isDeletingAccount.value) return;

    if (password.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your password to confirm');
      return;
    }

    isDeletingAccount.value = true;

    try {
      final accessToken = await secureStorage.read(key: 'accessToken');

      if (accessToken == null || accessToken.isEmpty) {
        AppErrorMsg.toastError(msg: 'Session expired. Please log in again.');
        Get.offAllNamed(Routes.LOGIN);
        return;
      }

      final response = await deleteAccountUseCase(password, accessToken);

      await secureStorage.delete(key: 'accessToken');
      await secureStorage.delete(key: 'refreshToken');

      final message = (response.data is Map && response.data['message'] != null)
          ? response.data['message'].toString()
          : 'Your account has been deleted successfully.';

      AppErrorMsg.toastSuccess(msg: message);
      Get.offAllNamed(Routes.LOGIN);
    } catch (e) {
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isDeletingAccount.value = false;
    }
  }

  // MARK: Login Action from UI

  Future<void> onLoginPressed() async {
    final identifier = loginIdentifierController.text.trim();
    final password = loginPasswordController.text;

    if (identifier.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your email or username');
      return;
    }
    if (password.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your password');
      return;
    }

    final (deviceOs, deviceName) = _getDeviceInfo();

    final params = LoginParams(
      identifier: identifier,
      password: password,
      deviceName: deviceName,
      deviceOs: deviceOs,
    );

    await login(params);
  }

  // MARK: Login API Call

  Future<void> login(LoginParams params) async {
    if (isLoggingIn.value) return;

    isLoggingIn.value = true;

    try {
      // 1. Call login API
      final result = await loginUseCase(params);

      // 2. Save authentication tokens
      await secureStorage.write(
        key: 'accessToken',
        value: result.tokens.accessToken,
      );

      await secureStorage.write(
        key: 'refreshToken',
        value: result.tokens.refreshToken,
      );

      // 3. Login succeeded
      AppErrorMsg.toastSuccess(msg: 'Welcome back!');

      // Navigate to Home screen
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isLoggingIn.value = false;
    }
  }

  // MARK: Forget Password Action from UI

  Future<void> onForgetPasswordPressed() async {
    final email = forgetPasswordEmailController.text.trim();

    if (email.isEmpty || !GetUtils.isEmail(email)) {
      AppErrorMsg.toastError(msg: 'Please enter a valid email address');
      return;
    }

    await forgetPassword(email);
  }

  // MARK: Forget Password API Call

  Future<void> forgetPassword(String email) async {
    if (isSendingForgetPassword.value) return;

    isSendingForgetPassword.value = true;

    try {
      final response = await forgetPasswordUseCase(email);

      final message = (response.data is Map && response.data['message'] != null)
          ? response.data['message'].toString()
          : 'Password reset link sent to your email!';

      AppErrorMsg.toastSuccess(msg: message);
      forgetPasswordEmailController.clear();
      Get.back();
    } catch (e) {
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isSendingForgetPassword.value = false;
    }
  }

  // MARK: Register Action from UI

  Future<void> onRegisterPressed() async {
    final fullName = fullNameController.text.trim();
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final passwordConfirmation = confirmPasswordController.text;
    final phone = phoneController.text.trim();

    if (fullName.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your full name');
      return;
    }
    if (username.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter a username');
      return;
    }
    if (email.isEmpty || !GetUtils.isEmail(email)) {
      AppErrorMsg.toastError(msg: 'Please enter a valid email address');
      return;
    }
    if (phone.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter your phone number');
      return;
    }
    if (password.isEmpty) {
      AppErrorMsg.toastError(msg: 'Please enter a password');
      return;
    }
    if (password.length < 6) {
      AppErrorMsg.toastError(msg: 'Password must be at least 6 characters');
      return;
    }
    if (password != passwordConfirmation) {
      AppErrorMsg.toastError(msg: 'Passwords do not match');
      return;
    }

    final (deviceOs, deviceName) = _getDeviceInfo();

    final params = RegisterParams(
      fullName: fullName,
      username: username,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      phone: phone,
      deviceName: deviceName,
      deviceOs: deviceOs,
    );

    await register(params);
  }

  // MARK: Register API Call

  Future<void> register(RegisterParams params) async {
    if (isRegistering.value) return;

    isRegistering.value = true;

    try {
      // 1. Call register API
      final result = await registerUseCase(params);

      // 2. Save authentication tokens
      await secureStorage.write(
        key: 'accessToken',
        value: result.tokens.accessToken,
      );

      await secureStorage.write(
        key: 'refreshToken',
        value: result.tokens.refreshToken,
      );

      // 3. Send verification email in background
      unawaited(
        sendVerificationInBackground(
          result.tokens.accessToken,
        ),
      );

      // 4. Registration succeeded
      AppErrorMsg.toastSuccess(
        msg: 'Your account has been created successfully!',
      );

      // Navigate to Home screen
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isRegistering.value = false;
    }
  }

  // MARK: Email Verification

  Future<void> sendVerificationInBackground(String accessToken) async {
    try {
      await sendEmailVerificationUseCase(accessToken: accessToken);
    } catch (_) {
      // Do not interrupt registration flow if sending verification email fails.
    }
  }

  // MARK: Logout

  Future<void> logout() async {
    if (isLoggingOut.value) return;

    isLoggingOut.value = true;

    try {
      final refreshToken = await secureStorage.read(
        key: 'refreshToken',
      );

      try {
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await logoutUseCase(refreshToken);
        }
      } catch (_) {
        // Network failure is acceptable.
      }

      try {
        await secureStorage.delete(key: 'accessToken');
        await secureStorage.delete(key: 'refreshToken');
      } catch (_) {
        AppErrorMsg.toastError(
          msg: 'Unable to clear session. Please try again.',
        );
        return;
      }

      Get.offAllNamed(Routes.LOGIN);
    } catch (_) {
      AppErrorMsg.toastError(
        msg: 'Something went wrong. Please try again.',
      );
    } finally {
      isLoggingOut.value = false;
    }
  }
}

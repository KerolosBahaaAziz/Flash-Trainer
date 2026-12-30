import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/network/api_exception.dart';
import '../../../data/providers/session_storage.dart';
import '../../../data/values/strings.dart';
import '../../../data/values/keys.dart';
import '../../../routes/route_navigation.dart';
import '../domain/entities/auth_tokens.dart';
import 'phone_number.dart';
import '../domain/entities/change_password_params.dart';
import '../domain/entities/login_params.dart';
import '../domain/entities/register_params.dart';
import '../domain/usecases/change_password_usecase.dart';
import '../domain/usecases/delete_account_usecase.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../domain/usecases/send_email_verification_usecase.dart';

class AuthController extends GetxController {
  AuthController({
    required this.logoutUseCase,
    required this.registerUseCase,
    required this.loginUseCase,
    required this.changePasswordUseCase,
    required this.deleteAccountUseCase,
    required this.sendEmailVerificationUseCase,
    FlutterSecureStorage? secureStorage,
  })  : secureStorage = secureStorage ?? const FlutterSecureStorage(),
        session = SessionStorage(secureStorage: secureStorage);

  final LogoutUseCase logoutUseCase;
  final RegisterUseCase registerUseCase;
  final LoginUseCase loginUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final SendEmailVerificationUseCase sendEmailVerificationUseCase;
  final FlutterSecureStorage secureStorage;

  /// Every token write goes through here, so the session interceptor can
  /// tell sessions apart (see SessionStorage.generation).
  final SessionStorage session;

  final isLoggingOut = false.obs;
  final isRegistering = false.obs;
  final isLoggingIn = false.obs;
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

  /// Empties every form field. This controller lives for the whole app
  /// (see AuthBinding), so the next member must not see the previous
  /// one's input.
  void clearForms() {
    for (final field in [
      fullNameController,
      usernameController,
      emailController,
      passwordController,
      confirmPasswordController,
      phoneController,
      loginIdentifierController,
      loginPasswordController,
      currentPasswordController,
      newPasswordController,
      confirmNewPasswordController,
    ]) {
      field.clear();
    }
    // The pending registration holds the previous member's password, and
    // one still waiting for the server must not bring it back.
    _registrationAttempt++;
    _unconfirmedRegistration = null;
    registrationUnconfirmed.value = false;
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
        clearForms();
        restartFromStartup();
        return;
      }

      final response = await deleteAccountUseCase(password, accessToken);

      await session.clear();

      final message = (response.data is Map && response.data['message'] != null)
          ? response.data['message'].toString()
          : 'Your account has been deleted successfully.';

      AppErrorMsg.toastSuccess(msg: message);
      clearForms();
      restartFromStartup();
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
      await session.startSession(
        accessToken: result.tokens.accessToken,
        refreshToken: result.tokens.refreshToken,
      );

      // 3. Login succeeded
      AppErrorMsg.toastSuccess(msg: 'Welcome back!');

      // Startup decides: verify email, onboarding or Home.
      clearForms();
      restartFromStartup();
    } catch (e, st) {
      debugPrint('[AUTH] login failed: $e\n$st');
      AppErrorMsg.toastError(
        msg: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      isLoggingIn.value = false;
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
    final internationalPhone = toEgyptianE164(phone);
    if (internationalPhone == null) {
      AppErrorMsg.toastError(msg: AppStrings.phoneInvalid);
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
      phone: internationalPhone,
      deviceName: deviceName,
      deviceOs: deviceOs,
    );

    await register(params);
  }

  // MARK: Register API Call

  /// The registration whose result never arrived (timeout or lost
  /// connection), kept so "Try again" can confirm it without retyping.
  RegisterParams? _unconfirmedRegistration;

  /// True when a registration may or may not have been created and the
  /// last attempt to find out also got no answer.
  final registrationUnconfirmed = false.obs;

  /// Changes whenever the forms are cleared (sign-in, sign-out, ...). A
  /// registration still waiting for the server checks it after every wait
  /// and drops its result if it changed: it must not save the previous
  /// member's details or sign them in for someone else.
  int _registrationAttempt = 0;

  bool _isStale(int attempt) => attempt != _registrationAttempt;

  Future<void> register(RegisterParams params) async {
    if (isRegistering.value) return;
    isRegistering.value = true;
    registrationUnconfirmed.value = false;
    final attempt = _registrationAttempt;
    try {
      final result = await registerUseCase(params);
      if (_isStale(attempt)) return;
      await _finishRegistration(result.tokens);
    } on ApiException catch (e) {
      if (_isStale(attempt)) return;
      if (e.statusCode == null) {
        // No answer: the server may still have created the account (it
        // sends the verification email before replying). Find out.
        AppErrorMsg.toastInfo(msg: AppStrings.stillWorking);
        await _confirmRegistration(params, attempt);
      } else {
        AppErrorMsg.toastError(msg: e.toString());
      }
    } catch (e, st) {
      if (_isStale(attempt)) return;
      debugPrint('[AUTH] register failed: $e\n$st');
      AppErrorMsg.toastError(msg: e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isRegistering.value = false;
    }
  }

  /// "Try again" after [registrationUnconfirmed].
  Future<void> retryUnconfirmedRegistration() async {
    final params = _unconfirmedRegistration;
    if (params == null || isRegistering.value) return;
    isRegistering.value = true;
    registrationUnconfirmed.value = false;
    try {
      await _confirmRegistration(params, _registrationAttempt);
    } finally {
      isRegistering.value = false;
    }
  }

  /// Sends the same registration again. If every identity field is now
  /// taken, it may be our own first attempt, so sign in with the same
  /// email and password: success proves the account is ours.
  Future<void> _confirmRegistration(RegisterParams params, int attempt) async {
    try {
      final result = await registerUseCase(params);
      if (_isStale(attempt)) return;
      await _finishRegistration(result.tokens);
      return;
    } on ApiException catch (e) {
      if (_isStale(attempt)) return;
      if (e.statusCode == null) return _markUnconfirmed(params);
      if (!_allIdentityTaken(e, params)) {
        _unconfirmedRegistration = null;
        AppErrorMsg.toastError(msg: e.toString());
        return;
      }
      try {
        final result = await loginUseCase(LoginParams(
          identifier: params.email,
          password: params.password,
          deviceName: params.deviceName,
          deviceOs: params.deviceOs,
        ));
        if (_isStale(attempt)) return;
        await _finishRegistration(result.tokens);
      } on ApiException catch (loginError) {
        if (_isStale(attempt)) return;
        if (loginError.statusCode == null) return _markUnconfirmed(params);
        // Not ours (AUTH_INVALID_CREDENTIALS): show the "already taken"
        // errors from the register attempt.
        _unconfirmedRegistration = null;
        AppErrorMsg.toastError(msg: e.toString());
      }
    }
  }

  bool _allIdentityTaken(ApiException e, RegisterParams params) {
    if (e.statusCode != 409) return false;
    final codes = e.details.map((d) => d.code).toSet();
    return codes.contains('USER_EMAIL_TAKEN') &&
        codes.contains('USER_USERNAME_TAKEN') &&
        (params.phone.isEmpty || codes.contains('USER_PHONE_TAKEN'));
  }

  void _markUnconfirmed(RegisterParams params) {
    _unconfirmedRegistration = params;
    registrationUnconfirmed.value = true;
  }

  Future<void> _finishRegistration(AuthTokens tokens) async {
    await session.startSession(
        accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
    _unconfirmedRegistration = null;
    // The server already sent the verification email while registering.
    AppErrorMsg.toastSuccess(
        msg: 'Your account has been created successfully!');
    // Startup decides: verify email, onboarding or Home.
    clearForms();
    restartFromStartup();
  }

  // MARK: Logout

  Future<void> logout() async {
    if (isLoggingOut.value) return;

    isLoggingOut.value = true;

    try {
      final refreshToken = await secureStorage.read(
        key: AppKeys.refreshToken,
      );

      try {
        if (refreshToken != null && refreshToken.isNotEmpty) {
          await logoutUseCase(refreshToken);
        }
      } catch (_) {
        // Network failure is acceptable.
      }

      try {
        await session.clear();
      } catch (_) {
        AppErrorMsg.toastError(
          msg: 'Unable to clear session. Please try again.',
        );
        return;
      }

      // Startup sees no session and opens Sign In.
      clearForms();
      restartFromStartup();
    } catch (_) {
      AppErrorMsg.toastError(
        msg: 'Something went wrong. Please try again.',
      );
    } finally {
      isLoggingOut.value = false;
    }
  }
}

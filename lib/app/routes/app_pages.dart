import 'package:get/get.dart';

import '../modules/auth/binding/auth_binding.dart';
import '../modules/auth/binding/email_not_verified_binding.dart';
import '../modules/auth/binding/forgot_password_binding.dart';
import '../modules/auth/binding/reset_password_binding.dart';
import '../modules/auth/binding/verify_email_binding.dart';
import '../modules/auth/views/change_password_view.dart';
import '../modules/auth/views/email_not_verified_view.dart';
import '../modules/auth/views/forget_password_view.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/profile_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/auth/views/reset_password_view.dart';
import '../modules/auth/views/verify_email_view.dart';
import '../modules/histroy/bindings/histroy_binding.dart';
import '../modules/histroy/views/history_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/startup/bindings/startup_binding.dart';
import '../modules/startup/views/startup_view.dart';
import '../modules/training/bindings/training_binding.dart';
import '../modules/training/views/training_view.dart';
import '../modules/user/bindings/edit_profile_binding.dart';
import '../modules/user/bindings/onboarding_binding.dart';
import '../modules/user/bindings/profile_binding.dart';
import '../modules/user/bindings/user_binding.dart';
import '../modules/user/views/edit_profile_view.dart';
import '../modules/user/views/onboarding_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  /// Decides Sign In / Onboarding / Home at launch.
  static const INITIAL = Routes.STARTUP;

  static final routes = [
    GetPage(
      name: _Paths.STARTUP,
      page: () => const StartupView(),
      bindings: [UserBinding(), StartupBinding()],
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.TRAINING,
      page: () => const TrainingView(),
      binding: TrainingBinding(),
    ),
    GetPage(
      name: _Paths.HISTROY,
      page: () => const HistoryView(),
      binding: HistroyBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.FORGET_PASSWORD,
      page: () => const ForgetPasswordView(),
      bindings: [AuthBinding(), ForgotPasswordBinding()],
    ),
    GetPage(
      name: _Paths.RESET_PASSWORD,
      page: () => const ResetPasswordView(),
      bindings: [AuthBinding(), ResetPasswordBinding()],
    ),
    GetPage(
      name: _Paths.VERIFY_EMAIL,
      page: () => const VerifyEmailView(),
      bindings: [AuthBinding(), VerifyEmailBinding()],
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      bindings: [AuthBinding(), UserBinding(), ProfileBinding()],
    ),
    GetPage(
      name: _Paths.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.ONBOARDING,
      page: () => const OnboardingView(),
      bindings: [UserBinding(), OnboardingBinding()],
    ),
    GetPage(
      name: _Paths.EDIT_PROFILE,
      page: () => const EditProfileView(),
      bindings: [UserBinding(), EditProfileBinding()],
    ),
    GetPage(
      name: _Paths.EMAIL_NOT_VERIFIED,
      page: () => const EmailNotVerifiedView(),
      bindings: [AuthBinding(), UserBinding(), EmailNotVerifiedBinding()],
    ),
  ];
}

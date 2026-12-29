class ApiEndpoints {
  ApiEndpoints._();

  /// Backend address, chosen when the app is run or built:
  ///
  ///   flutter run                                         -> local backend on the emulator
  ///   flutter run --dart-define-from-file=config/dev.json -> cloud dev server
  ///
  /// Not a secret: anything shipped in the app can be read from it. It lives
  /// outside the code only so switching servers needs no code change.
  static const String _rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/',
  );

  /// Always ends with `/`: Dio joins the base URL and the paths below with no
  /// separator, so `https://host` + `api/v1/...` would become `https://hostapi/v1/...`.
  static String get baseUrl =>
      _rawBaseUrl.endsWith('/') ? _rawBaseUrl : '$_rawBaseUrl/';

  static const String register = 'api/v1/auth/register';
  static const String emailVerification = 'api/v1/auth/email-verification';
  static const String emailVerificationConfirm =
      'api/v1/auth/email-verification/confirm';
  static const String login = 'api/v1/auth/login';
  static const String refresh = 'api/v1/auth/refresh';
  static const String logout = 'api/v1/auth/logout';
  static const String forgetPassword = 'api/v1/auth/password-reset';
  static const String changePassword = 'api/v1/auth/password';
  static const String deleteAccount = 'api/v1/users/me';

  // Users (signed-in member's own account)
  static const String usersMe = 'api/v1/users/me';
  static const String usersMeOnboarding = 'api/v1/users/me/onboarding';
  static const String usersMeProfile = 'api/v1/users/me/profile';
  static const String passwordResetConfirm =
      'api/v1/auth/password-reset/confirm';
}

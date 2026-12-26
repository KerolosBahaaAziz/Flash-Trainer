class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://localhost/docs';

  static const String register = 'api/v1/auth/register';
  static const String emailVerification = 'api/v1/auth/email-verification';
  static const String login = 'api/v1/auth/login';
  static const String refresh = 'api/v1/auth/refresh';
  static const String logout = 'api/v1/auth/logout';
  static const String forgetPassword = 'api/v1/auth/password-reset';
  static const String changePassword = 'api/v1/auth/password';
  static const String deleteAccount = 'api/v1/users/me';
}

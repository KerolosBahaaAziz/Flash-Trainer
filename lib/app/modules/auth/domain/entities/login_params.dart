class LoginParams {
  final String identifier;
  final String password;
  final String deviceName;
  final String deviceOs;

  const LoginParams({
    required this.identifier,
    required this.password,
    required this.deviceName,
    required this.deviceOs,
  });
}

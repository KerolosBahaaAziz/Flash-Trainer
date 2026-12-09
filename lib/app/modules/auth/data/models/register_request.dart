import '../../domain/entities/register_params.dart';

class RegisterRequest {
  const RegisterRequest(
      {required this.fullName,
      required this.username,
      required this.email,
      required this.password,
      required this.passwordConfirmation,
      required this.phone,
      required this.deviceName,
      required this.deviceOs});

  final String fullName,
      username,
      email,
      password,
      passwordConfirmation,
      phone,
      deviceName,
      deviceOs;

  factory RegisterRequest.fromParams(RegisterParams p) => RegisterRequest(
      fullName: p.fullName,
      username: p.username,
      email: p.email,
      password: p.password,
      passwordConfirmation: p.passwordConfirmation,
      phone: p.phone,
      deviceName: p.deviceName,
      deviceOs: p.deviceOs);

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'username': username,
        'email': email,
        'password': password,
        'passwordConfirmation': passwordConfirmation,
        'phone': phone,
        'deviceName': deviceName,
        'deviceOs': deviceOs
      };
}

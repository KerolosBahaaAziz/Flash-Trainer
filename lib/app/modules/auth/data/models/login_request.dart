
class LoginRequest {
  final String identifier;
  final String password;
  final String deviceName;
  final String deviceOs;

  const LoginRequest({
    required this.identifier,
    required this.password,
    required this.deviceName,
    required this.deviceOs,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) {
    return LoginRequest(
      identifier: json['identifier'] as String,
      password: json['password'] as String,
      deviceName: json['deviceName'] as String,
      deviceOs: json['deviceOs'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'password': password,
      'deviceName': deviceName,
      'deviceOs': deviceOs,
    };
  }
}

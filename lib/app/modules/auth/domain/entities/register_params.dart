class RegisterParams {
  const RegisterParams(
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
}

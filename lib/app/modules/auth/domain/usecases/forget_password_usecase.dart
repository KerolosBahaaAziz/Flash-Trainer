import '../../../../data/models/base_response.dart';
import '../repositories/auth_repository.dart';

class ForgetPasswordUseCase {
  const ForgetPasswordUseCase(this.repository);
  final AuthRepository repository;

  Future<BaseResponse> call(String email) => repository.forgetPassword(email);
}

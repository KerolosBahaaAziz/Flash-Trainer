import '../../../../data/models/base_response.dart';
import '../entities/change_password_params.dart';
import '../repositories/auth_repository.dart';

class ChangePasswordUseCase {
  const ChangePasswordUseCase(this.repository);
  final AuthRepository repository;

  Future<BaseResponse> call(ChangePasswordParams params) =>
      repository.changePassword(params);
}

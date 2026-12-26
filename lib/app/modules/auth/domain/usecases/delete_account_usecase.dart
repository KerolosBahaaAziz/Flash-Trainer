import '../../../../data/models/base_response.dart';
import '../repositories/auth_repository.dart';

class DeleteAccountUseCase {
  const DeleteAccountUseCase(this.repository);
  final AuthRepository repository;

  Future<BaseResponse> call(String password, String accessToken) =>
      repository.deleteAccount(password, accessToken);
}

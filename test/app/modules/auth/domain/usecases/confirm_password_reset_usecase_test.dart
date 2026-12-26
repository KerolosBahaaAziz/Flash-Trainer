import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/reset_password_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/confirm_password_reset_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  const params = ResetPasswordParams(
    token: 'tok',
    newPassword: 'abcdefg1',
    newPasswordConfirmation: 'abcdefg1',
  );

  test('passes the params to the repository', () async {
    final repository = FakeAuthRepository();
    ResetPasswordParams? received;
    repository.onConfirmReset = (p) async => received = p;

    await ConfirmPasswordResetUseCase(repository)(params);

    expect(received, same(params));
  });

  test('rethrows the repository failure', () {
    final repository = FakeAuthRepository()
      ..onConfirmReset = (_) async =>
          throw const AuthFailure(AuthFailureType.linkExpired, 'expired');

    expect(
      () => ConfirmPasswordResetUseCase(repository)(params),
      throwsA(isA<AuthFailure>()
          .having((f) => f.type, 'type', AuthFailureType.linkExpired)),
    );
  });
}

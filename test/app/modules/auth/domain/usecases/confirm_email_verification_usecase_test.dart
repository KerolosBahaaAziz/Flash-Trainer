import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/email_verification_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/usecases/confirm_email_verification_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  test('passes the token and returns the repository result', () async {
    const expected =
        EmailVerificationResult(isEmailVerified: true, alreadyVerified: false);
    String? received;
    final repository = FakeAuthRepository()
      ..onConfirmEmail = (token) async {
        received = token;
        return expected;
      };

    final result = await ConfirmEmailVerificationUseCase(repository)('tok');

    expect(received, 'tok');
    expect(result, same(expected));
  });
}

import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/confirm_password_reset_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/reset_password_params.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sends exactly the three fields the backend expects, untrimmed', () {
    const params = ResetPasswordParams(
      token: 'tok',
      newPassword: ' pass word1 ',
      newPasswordConfirmation: ' pass word1 ',
    );

    expect(ConfirmPasswordResetRequest.fromParams(params).toJson(), {
      'token': 'tok',
      'newPassword': ' pass word1 ',
      'newPasswordConfirmation': ' pass word1 ',
    });
  });

  test('params never print their values', () {
    const params = ResetPasswordParams(
      token: 'tok',
      newPassword: 'secret1',
      newPasswordConfirmation: 'secret1',
    );
    expect(params.toString(), isNot(contains('tok')));
    expect(params.toString(), isNot(contains('secret1')));
  });
}

import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/confirm_email_verification_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/email_verification_result_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> envelope({required bool alreadyVerified}) => {
        'success': true,
        'data': {'isEmailVerified': true, 'alreadyVerified': alreadyVerified},
        'meta': {'requestId': 'r', 'timestamp': 't'},
      };

  test('reads a fresh verification', () {
    final result = EmailVerificationResultResponse.fromJson(
      envelope(alreadyVerified: false),
    ).toEntity();

    expect(result.isEmailVerified, isTrue);
    expect(result.alreadyVerified, isFalse);
  });

  test('reads an already verified email', () {
    final result = EmailVerificationResultResponse.fromJson(
      envelope(alreadyVerified: true),
    ).toEntity();

    expect(result.alreadyVerified, isTrue);
  });

  test('the request body is just the token', () {
    expect(const ConfirmEmailVerificationRequest(token: 'tok').toJson(),
        {'token': 'tok'});
  });
}

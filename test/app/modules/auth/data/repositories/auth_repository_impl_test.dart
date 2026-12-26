import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/email_verification_result_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/repositories/auth_repository_impl.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/reset_password_params.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

ApiException apiError(String code, {int? status = 400, String? detailField}) =>
    ApiException(
      message: 'server says $code',
      statusCode: status,
      code: code,
      details: detailField == null
          ? const []
          : [ApiErrorDetail(field: detailField, code: 'X', message: 'detail')],
    );

void main() {
  late FakeAuthRemoteDataSource dataSource;
  late AuthRepositoryImpl repository;

  setUp(() {
    dataSource = FakeAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remoteDataSource: dataSource);
  });

  group('confirmPasswordReset', () {
    const params = ResetPasswordParams(
      token: 'tok',
      newPassword: 'abcdefg1',
      newPasswordConfirmation: 'abcdefg1',
    );

    Future<AuthFailureType> failureFor(ApiException error) async {
      dataSource.onConfirmReset = (_) async => throw error;
      try {
        await repository.confirmPasswordReset(params);
      } on AuthFailure catch (f) {
        return f.type;
      }
      fail('expected an AuthFailure');
    }

    test('sends the params and completes on success', () async {
      dataSource.onConfirmReset = (_) async {};
      await repository.confirmPasswordReset(params);
      expect(dataSource.lastResetRequest!.toJson()['token'], 'tok');
    });

    test('maps the link errors', () async {
      expect(await failureFor(apiError('AUTH_LINK_EXPIRED')),
          AuthFailureType.linkExpired);
      expect(await failureFor(apiError('AUTH_LINK_USED')),
          AuthFailureType.linkUsed);
      expect(await failureFor(apiError('AUTH_LINK_INVALID')),
          AuthFailureType.linkInvalid);
    });

    test('a validation error on newPassword is a weak password', () async {
      expect(
        await failureFor(
            apiError('VALIDATION_FAILED', detailField: 'newPassword')),
        AuthFailureType.weakPassword,
      );
    });

    test('a validation error on token is an invalid link', () async {
      expect(
        await failureFor(apiError('VALIDATION_FAILED', detailField: 'token')),
        AuthFailureType.linkInvalid,
      );
    });

    test('rate limit, no response, and anything else', () async {
      expect(await failureFor(apiError('RATE_LIMIT_EXCEEDED', status: 429)),
          AuthFailureType.rateLimited);
      expect(await failureFor(apiError('', status: null)),
          AuthFailureType.network);
      expect(await failureFor(apiError('INTERNAL_ERROR', status: 500)),
          AuthFailureType.unknown);
    });

    test('keeps the server message', () async {
      dataSource.onConfirmReset = (_) async => throw apiError('AUTH_LINK_USED');
      expect(
        () => repository.confirmPasswordReset(params),
        throwsA(isA<AuthFailure>()
            .having((f) => f.message, 'message', 'server says AUTH_LINK_USED')),
      );
    });
  });

  group('confirmEmailVerification', () {
    Future<AuthFailureType> failureFor(Object error) async {
      dataSource.onConfirmEmail = (_) async => throw error;
      try {
        await repository.confirmEmailVerification('tok');
      } on AuthFailure catch (f) {
        return f.type;
      }
      fail('expected an AuthFailure');
    }

    test('returns the result', () async {
      dataSource.onConfirmEmail = (request) async {
        expect(request.token, 'tok');
        return const EmailVerificationResultResponse(
          isEmailVerified: true,
          alreadyVerified: true,
        );
      };

      final result = await repository.confirmEmailVerification('tok');
      expect(result.alreadyVerified, isTrue);
    });

    test('maps the errors', () async {
      expect(await failureFor(apiError('AUTH_LINK_EXPIRED')),
          AuthFailureType.linkExpired);
      expect(await failureFor(apiError('AUTH_LINK_INVALID')),
          AuthFailureType.linkInvalid);
      expect(
          await failureFor(apiError('VALIDATION_FAILED', detailField: 'token')),
          AuthFailureType.linkInvalid);
      expect(await failureFor(apiError('RATE_LIMIT_EXCEEDED', status: 429)),
          AuthFailureType.rateLimited);
      expect(await failureFor(apiError('', status: null)),
          AuthFailureType.network);
    });
  });

  group('sendEmailVerification', () {
    Future<AuthFailureType> failureFor(ApiException error) async {
      dataSource.onSendVerification = (_) async => throw error;
      try {
        await repository.sendEmailVerification(accessToken: 'a');
      } on AuthFailure catch (f) {
        return f.type;
      }
      fail('expected an AuthFailure');
    }

    test('an expired sign-in is a session problem', () async {
      expect(await failureFor(apiError('AUTH_TOKEN_EXPIRED', status: 401)),
          AuthFailureType.sessionExpired);
    });

    test('an already verified email is reported as such', () async {
      expect(
          await failureFor(
              apiError('AUTH_EMAIL_ALREADY_VERIFIED', status: 409)),
          AuthFailureType.emailAlreadyVerified);
    });
  });
}

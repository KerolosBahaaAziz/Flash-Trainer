import 'dart:async';

import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/onboarding_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/profile_form_state.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/complete_onboarding_usecase.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeUserRepository repository;
  late OnboardingController controller;
  late List<String> routes;
  late List<String> errors;

  setUp(() {
    repository = FakeUserRepository()
      ..onCompleteOnboarding = (_) async => fullAccount;
    routes = [];
    errors = [];
    controller = OnboardingController(
      completeOnboardingUseCase: CompleteOnboardingUseCase(repository),
      goTo: routes.add,
      showError: errors.add,
    );
  });

  tearDown(() => controller.onClose());

  test('skip sends empty details and opens Home', () async {
    await controller.onSkip();

    expect(repository.onboardingCalls.single.isEmpty, isTrue);
    expect(routes, [Routes.HOME]);
  });

  test('continue sends only the filled fields', () async {
    controller.form.toggleGender(Gender.male);
    controller.form.heightController.text = '180.5';

    await controller.onContinue();

    final sent = repository.onboardingCalls.single;
    expect(sent.gender, Gender.male);
    expect(sent.heightCm, 180.5);
    expect(sent.weightKg, isNull);
    expect(sent.dateOfBirth, isNull);
    expect(routes, [Routes.HOME]);
  });

  test('an invalid height blocks the call', () async {
    controller.form.heightController.text = '300';

    await controller.onContinue();

    expect(repository.onboardingCalls, isEmpty);
    expect(controller.form.fieldErrors[ProfileField.heightCm], isNotNull);
    expect(routes, isEmpty);
  });

  test('server field errors are shown on the field, input kept', () async {
    repository.onCompleteOnboarding = (_) async => throw const ApiException(
          message: 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_FAILED',
          details: [ApiErrorDetail(field: 'weightKg', message: 'too heavy')],
        );
    controller.form.weightController.text = '80';

    await controller.onContinue();

    expect(controller.form.fieldErrors[ProfileField.weightKg], 'too heavy');
    expect(controller.form.weightController.text, '80');
    expect(errors, isEmpty);
    expect(routes, isEmpty);
  });

  test('other errors are shown as a message and the member stays', () async {
    repository.onCompleteOnboarding =
        (_) async => throw const ApiException(message: "Can't reach");

    await controller.onSkip();

    expect(errors, ["Can't reach"]);
    expect(routes, isEmpty);
    expect(controller.isSubmitting.value, isFalse);
  });

  test('a second tap while sending is ignored', () async {
    final pending = Completer<void>();
    repository.onCompleteOnboarding = (_) async {
      await pending.future;
      return fullAccount;
    };

    final first = controller.onSkip();
    await controller.onSkip();
    await controller.onContinue();
    pending.complete();
    await first;

    expect(repository.onboardingCalls, hasLength(1));
  });
}

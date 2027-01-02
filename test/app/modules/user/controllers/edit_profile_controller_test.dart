import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/edit_profile_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/profile_form_state.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/field_change.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/user_account.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/usecases/update_profile_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeUserRepository repository;
  late EditProfileController controller;
  late List<UserAccount?> closed;
  late List<String> errors;

  EditProfileController build(UserAccount original) {
    final c = EditProfileController(
      updateProfileUseCase: UpdateProfileUseCase(repository),
      original: original,
      close: closed.add,
      showError: errors.add,
      showSuccess: (_) {},
    )..onInit();
    return c;
  }

  setUp(() {
    repository = FakeUserRepository()
      ..onUpdateProfile = (_) async => emptyAccount;
    closed = [];
    errors = [];
    controller = build(fullAccount);
  });

  tearDown(() => controller.onClose());

  test('the form starts with the current values', () {
    expect(controller.fullNameController.text, fullAccount.fullName);
    expect(controller.form.heightController.text, '165.5');
    expect(controller.form.weightController.text, '60');
    expect(controller.form.gender.value, Gender.female);
  });

  test('changing only the weight sends only the weight', () async {
    controller.form.weightController.text = '62.5';

    await controller.onSave();

    final sent = repository.updateCalls.single;
    expect(sent.weightKg, const FieldChange<double>(62.5));
    expect(sent.fullName, isNull);
    expect(sent.heightCm, isNull);
    expect(sent.gender, isNull);
    expect(sent.dateOfBirth, isNull);
    expect(closed, [same(emptyAccount)]);
  });

  test('an emptied height and an unselected gender are cleared', () async {
    controller.form.heightController.text = '';
    controller.form.toggleGender(Gender.female);

    await controller.onSave();

    final sent = repository.updateCalls.single;
    expect(sent.heightCm, const FieldChange<double>(null));
    expect(sent.gender, const FieldChange<Gender>(null));
  });

  test('no changes: nothing is sent, the form closes', () async {
    await controller.onSave();

    expect(repository.updateCalls, isEmpty);
    expect(closed, [null]);
  });

  test('an empty name blocks the save', () async {
    controller.fullNameController.text = '   ';

    await controller.onSave();

    expect(repository.updateCalls, isEmpty);
    expect(controller.form.fieldErrors[ProfileField.fullName],
        AppStrings.fullNameRequired);
    expect(closed, isEmpty);
  });

  test('a new name is sent trimmed', () async {
    controller.fullNameController.text = '  Ada King  ';

    await controller.onSave();

    expect(repository.updateCalls.single.fullName,
        const FieldChange<String>('Ada King'));
  });

  test('values added to an empty profile are sent', () async {
    controller.onClose();
    controller = build(emptyAccount);
    controller.form.heightController.text = '170';

    await controller.onSave();

    expect(
        repository.updateCalls.single.heightCm, const FieldChange<double>(170));
  });

  test('server field errors go under the field', () async {
    repository.onUpdateProfile = (_) async => throw const ApiException(
          message: 'Validation failed',
          statusCode: 400,
          code: 'VALIDATION_FAILED',
          details: [ApiErrorDetail(field: 'fullName', message: 'too long')],
        );
    controller.fullNameController.text = 'New Name';

    await controller.onSave();

    expect(controller.form.fieldErrors[ProfileField.fullName], 'too long');
    expect(errors, isEmpty);
    expect(closed, isEmpty);
  });
}

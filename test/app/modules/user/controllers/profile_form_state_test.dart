import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/profile_form_state.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/controllers/profile_formatters.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProfileFormState form;

  setUp(() => form = ProfileFormState());
  tearDown(() => form.dispose());

  test('fill shows numbers without a trailing .0', () {
    form.fill(heightCm: 178, weightKg: 72.5, gender: Gender.male);

    expect(form.heightController.text, '178');
    expect(form.weightController.text, '72.5');
    expect(form.gender.value, Gender.male);
  });

  test('validate marks every invalid field', () {
    form.heightController.text = '300';
    form.weightController.text = '72.55';
    form.pickDateOfBirth(DateTime.now().add(const Duration(days: 2)));

    expect(form.validate(), isFalse);
    expect(form.fieldErrors[ProfileField.heightCm], AppStrings.heightInvalid);
    expect(form.fieldErrors[ProfileField.weightKg], AppStrings.weightInvalid);
    expect(form.fieldErrors[ProfileField.dateOfBirth],
        AppStrings.dateOfBirthInFuture);
  });

  test('empty fields are valid and give null values', () {
    expect(form.validate(), isTrue);
    expect(form.heightCm, isNull);
    expect(form.weightKg, isNull);
  });

  test('tapping the selected gender clears it', () {
    form.toggleGender(Gender.female);
    form.toggleGender(Gender.female);

    expect(form.gender.value, isNull);
  });

  test('server details go under their fields', () {
    final shown = form.showServerErrors(const [
      ApiErrorDetail(field: 'heightCm', message: 'too tall'),
    ]);

    expect(shown, isTrue);
    expect(form.fieldErrors[ProfileField.heightCm], 'too tall');
  });

  test('formatters', () {
    expect(formatDate(DateTime.utc(2001, 5, 14)), '14 May 2001');
    expect(formatMeasurement(60), '60');
    expect(formatMeasurement(165.5), '165.5');
    expect(genderLabel(Gender.preferNotToSay), AppStrings.genderPreferNotToSay);
  });
}

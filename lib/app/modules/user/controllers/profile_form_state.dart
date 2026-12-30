import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/network/api_exception.dart';
import '../../../data/values/strings.dart';
import '../domain/entities/gender.dart';
import '../domain/profile_rules.dart';
import 'profile_formatters.dart';

/// Field keys, the same names the backend uses in `details[].field`.
class ProfileField {
  ProfileField._();

  static const fullName = 'fullName';
  static const dateOfBirth = 'dateOfBirth';
  static const gender = 'gender';
  static const heightCm = 'heightCm';
  static const weightKg = 'weightKg';
}

/// The date of birth, gender, height and weight fields shared by Onboarding
/// and Edit profile, with their error messages.
///
/// The owning controller must call [dispose] in its `onClose`.
class ProfileFormState {
  final dateOfBirth = Rxn<DateTime>();
  final gender = Rxn<Gender>();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  /// Message per field key ([ProfileField]); a missing key means no error.
  final fieldErrors = <String, String>{}.obs;

  /// Puts existing values in the fields (Edit profile).
  void fill({
    DateTime? dateOfBirth,
    Gender? gender,
    double? heightCm,
    double? weightKg,
  }) {
    this.dateOfBirth.value = dateOfBirth;
    this.gender.value = gender;
    heightController.text = heightCm == null ? '' : formatMeasurement(heightCm);
    weightController.text = weightKg == null ? '' : formatMeasurement(weightKg);
  }

  void pickDateOfBirth(DateTime? date) {
    dateOfBirth.value = date;
    fieldErrors.remove(ProfileField.dateOfBirth);
  }

  /// Selects [value], or clears the answer when it is already selected.
  void toggleGender(Gender value) {
    gender.value = gender.value == value ? null : value;
    fieldErrors.remove(ProfileField.gender);
  }

  /// The entered height, or `null` when the field is empty. Call after
  /// [validate] succeeded.
  double? get heightCm => ProfileRules.parseMeasurement(heightController.text);

  double? get weightKg => ProfileRules.parseMeasurement(weightController.text);

  /// Checks the four fields with the backend's rules and shows a message
  /// under each invalid one. Returns `true` when all are valid.
  bool validate() {
    for (final key in [
      ProfileField.dateOfBirth,
      ProfileField.gender,
      ProfileField.heightCm,
      ProfileField.weightKg,
    ]) {
      fieldErrors.remove(key);
    }
    final problems = {
      ProfileField.dateOfBirth:
          ProfileRules.checkDateOfBirth(dateOfBirth.value),
      ProfileField.heightCm: ProfileRules.checkHeight(heightController.text),
      ProfileField.weightKg: ProfileRules.checkWeight(weightController.text),
    };
    problems.forEach((key, violation) {
      if (violation != null) fieldErrors[key] = violation.message;
    });
    return fieldErrors.isEmpty;
  }

  /// Shows the server's `VALIDATION_FAILED` details under their fields.
  /// Returns `false` when none of them belongs to a field on the form.
  bool showServerErrors(List<ApiErrorDetail> details) {
    var shown = false;
    for (final detail in details) {
      final field = detail.field;
      if (field == null) continue;
      fieldErrors[field] = detail.message ?? AppStrings.connectionProblem;
      shown = true;
    }
    return shown;
  }

  void dispose() {
    heightController.dispose();
    weightController.dispose();
  }
}

extension ProfileRuleViolationMessage on ProfileRuleViolation {
  String get message => switch (this) {
        ProfileRuleViolation.heightInvalid => AppStrings.heightInvalid,
        ProfileRuleViolation.weightInvalid => AppStrings.weightInvalid,
        ProfileRuleViolation.dateOfBirthInFuture =>
          AppStrings.dateOfBirthInFuture,
        ProfileRuleViolation.dateOfBirthTooOld => AppStrings.dateOfBirthTooOld,
        ProfileRuleViolation.fullNameRequired => AppStrings.fullNameRequired,
        ProfileRuleViolation.fullNameTooLong => AppStrings.fullNameTooLong,
      };
}

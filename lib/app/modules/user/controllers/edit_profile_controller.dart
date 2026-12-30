import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/network/api_exception.dart';
import '../../../data/values/strings.dart';
import '../domain/entities/field_change.dart';
import '../domain/entities/profile_changes.dart';
import '../domain/entities/user_account.dart';
import '../domain/profile_rules.dart';
import '../domain/usecases/update_profile_usecase.dart';
import 'profile_form_state.dart';

/// Edit full name, date of birth, gender, height and weight. Only the fields
/// that changed are sent; an emptied field is cleared (name can't be).
class EditProfileController extends GetxController {
  EditProfileController({
    required this.updateProfileUseCase,
    required this.original,
    void Function(UserAccount? updated)? close,
    void Function(String message)? showError,
    void Function(String message)? showSuccess,
  })  : _close = close ?? ((updated) => Get.back(result: updated)),
        _showError = showError ?? ((msg) => AppErrorMsg.toastError(msg: msg)),
        _showSuccess =
            showSuccess ?? ((msg) => AppErrorMsg.toastSuccess(msg: msg));

  final UpdateProfileUseCase updateProfileUseCase;

  /// The account as it was when the form opened.
  final UserAccount original;
  final void Function(UserAccount? updated) _close;
  final void Function(String message) _showError;
  final void Function(String message) _showSuccess;

  final form = ProfileFormState();
  late final fullNameController =
      TextEditingController(text: original.fullName);
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    form.fill(
      dateOfBirth: original.dateOfBirth,
      gender: original.gender,
      heightCm: original.heightCm,
      weightKg: original.weightKg,
    );
  }

  void onFullNameChanged(String _) =>
      form.fieldErrors.remove(ProfileField.fullName);

  Future<void> onSave() async {
    if (isSubmitting.value) return;

    final fieldsValid = form.validate();
    final nameProblem = ProfileRules.checkFullName(fullNameController.text);
    if (nameProblem != null) {
      form.fieldErrors[ProfileField.fullName] = nameProblem.message;
    } else {
      form.fieldErrors.remove(ProfileField.fullName);
    }
    if (!fieldsValid || nameProblem != null) return;

    final changes = buildChanges();
    if (changes.isEmpty) {
      _close(null);
      return;
    }

    isSubmitting.value = true;
    try {
      final updated = await updateProfileUseCase(changes);
      _showSuccess(AppStrings.profileUpdated);
      _close(updated);
    } on ApiException catch (error) {
      final onFields = error.code == 'VALIDATION_FAILED' &&
          form.showServerErrors(error.details);
      if (!onFields) _showError(error.message);
    } catch (_) {
      _showError('Something went wrong. Please try again.');
    } finally {
      isSubmitting.value = false;
    }
  }

  /// What differs from [original]. Call after the form is valid.
  ProfileChanges buildChanges() {
    FieldChange<T>? diff<T>(T? now, T? before, [bool Function(T, T)? same]) {
      if (now == null && before == null) return null;
      if (now != null && before != null && (same ?? _equal)(now, before)) {
        return null;
      }
      return FieldChange<T>(now);
    }

    final name = fullNameController.text.trim();
    return ProfileChanges(
      fullName: name == original.fullName ? null : FieldChange(name),
      dateOfBirth: diff<DateTime>(
          form.dateOfBirth.value, original.dateOfBirth, _sameDay),
      gender: diff(form.gender.value, original.gender),
      heightCm: diff(form.heightCm, original.heightCm),
      weightKg: diff(form.weightKg, original.weightKg),
    );
  }

  static bool _equal<T>(T a, T b) => a == b;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void onClose() {
    fullNameController.dispose();
    form.dispose();
    super.onClose();
  }
}

import 'package:get/get.dart';

import '../../../data/errors/errors.dart';
import '../../../data/network/api_exception.dart';
import '../../../routes/app_pages.dart';
import '../domain/entities/profile_details.dart';
import '../domain/usecases/complete_onboarding_usecase.dart';
import 'profile_form_state.dart';

/// One-screen onboarding: the member may fill any of the four fields, or skip.
/// Either way the account is marked onboarded and Home opens.
class OnboardingController extends GetxController {
  OnboardingController({
    required this.completeOnboardingUseCase,
    void Function(String route)? goTo,
    void Function(String message)? showError,
  })  : _goTo = goTo ?? ((route) => Get.offAllNamed(route)),
        _showError = showError ?? ((msg) => AppErrorMsg.toastError(msg: msg));

  final CompleteOnboardingUseCase completeOnboardingUseCase;
  final void Function(String route) _goTo;
  final void Function(String message) _showError;

  final form = ProfileFormState();
  final isSubmitting = false.obs;

  /// Sends the filled-in fields, after checking them.
  Future<void> onContinue() async {
    if (isSubmitting.value) return;
    if (!form.validate()) return;
    await _submit(ProfileDetails(
      dateOfBirth: form.dateOfBirth.value,
      gender: form.gender.value,
      heightCm: form.heightCm,
      weightKg: form.weightKg,
    ));
  }

  /// Sends nothing: the member is marked onboarded with an empty profile.
  Future<void> onSkip() async {
    if (isSubmitting.value) return;
    await _submit(const ProfileDetails());
  }

  Future<void> _submit(ProfileDetails details) async {
    isSubmitting.value = true;
    try {
      await completeOnboardingUseCase(details);
      _goTo(Routes.HOME);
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

  @override
  void onClose() {
    form.dispose();
    super.onClose();
  }
}

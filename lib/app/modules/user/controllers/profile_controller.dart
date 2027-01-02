import 'package:get/get.dart';

import '../../../data/network/api_exception.dart';
import '../../../data/values/strings.dart';
import '../domain/entities/user_account.dart';
import '../domain/usecases/get_current_user_usecase.dart';

/// The account shown on the Profile screen.
class ProfileController extends GetxController {
  ProfileController({required this.getCurrentUserUseCase});

  final GetCurrentUserUseCase getCurrentUserUseCase;

  final account = Rxn<UserAccount>();
  final isLoading = false.obs;

  /// Why loading failed, or `null`.
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (isLoading.value) return;
    isLoading.value = true;
    error.value = null;
    try {
      account.value = await getCurrentUserUseCase();
    } on ApiException catch (e) {
      error.value =
          e.statusCode == null ? AppStrings.connectionProblem : e.message;
    } catch (_) {
      error.value = AppStrings.connectionProblem;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retry() => load();

  /// Shows the account returned by a successful edit.
  void replaceAccount(UserAccount updated) {
    account.value = updated;
    error.value = null;
  }
}

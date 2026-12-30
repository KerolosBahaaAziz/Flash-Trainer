import 'package:get/get.dart';

import '../../../data/network/api_exception.dart';
import '../../../data/providers/session_storage.dart';
import '../../../data/values/strings.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/route_navigation.dart';
import '../../user/domain/usecases/get_current_user_usecase.dart';

enum StartupStatus { checking, unreachable }

/// The app's first screen: decides where the member starts
/// (contracts/navigation.md "Launch decision").
///
/// - no saved session → Sign In
/// - saved session → ask the server: email not verified → Verify email,
///   not onboarded → Onboarding, else Home
/// - session ended → Sign In
/// - server unreachable → message with Retry (no guessing)
///
/// Email links wait until this has decided, so a link screen opens on top of
/// the destination instead of being closed by it.
class StartupController extends GetxController {
  StartupController({
    required this.session,
    required this.getCurrentUserUseCase,
    required void Function() markLinksReady,
    void Function(String route, [Object? arguments])? goTo,
    void Function(String route)? showOnlyRoute,
  })  : _markLinksReady = markLinksReady,
        _goTo = goTo ??
            ((route, [arguments]) =>
                Get.offAllNamed(route, arguments: arguments)),
        _showOnly = showOnlyRoute ?? showOnly;

  final SessionStorage session;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final void Function() _markLinksReady;
  final void Function(String route, [Object? arguments]) _goTo;
  final void Function(String route) _showOnly;

  final status = StartupStatus.checking.obs;
  final errorMessage = ''.obs;

  bool _linksReleased = false;
  bool _busy = false;

  @override
  void onReady() {
    super.onReady();
    check();
  }

  Future<void> retry() => check();

  Future<void> check() async {
    if (_busy) return;
    _busy = true;
    status.value = StartupStatus.checking;
    try {
      if (!await session.hasSession()) {
        _goTo(Routes.LOGIN);
        return;
      }
      final account = await getCurrentUserUseCase();
      if (!account.isEmailVerified) {
        _goTo(Routes.EMAIL_NOT_VERIFIED, account.email);
      } else {
        _goTo(account.isOnboarded ? Routes.HOME : Routes.ONBOARDING);
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        // The session can't be used any more. The session interceptor has
        // normally cleared it and shown a message already; this only makes
        // sure Sign In is shown, without a second message.
        await session.clear();
        _showOnly(Routes.LOGIN);
      } else {
        _showUnreachable(error.statusCode == null
            ? AppStrings.connectionProblem
            : error.message);
      }
    } catch (_) {
      _showUnreachable(AppStrings.connectionProblem);
    } finally {
      _busy = false;
      _releaseLinks();
    }
  }

  void _showUnreachable(String message) {
    errorMessage.value = message;
    status.value = StartupStatus.unreachable;
  }

  void _releaseLinks() {
    if (_linksReleased) return;
    _linksReleased = true;
    _markLinksReady();
  }
}

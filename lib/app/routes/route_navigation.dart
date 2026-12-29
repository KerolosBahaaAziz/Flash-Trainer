import 'package:get/get.dart';

import 'app_pages.dart';
import 'route_stack_observer.dart';

bool isInStack(String route) => RouteStackObserver.instance.contains(route);

/// Shows [route] with nothing above it.
///
/// If [route] is already on the stack, pops back to it and keeps that page.
/// Otherwise clears the stack and opens it.
///
/// Never use `Get.offAllNamed(route)` while [route] is underneath. GetX 4.6.6
/// then creates a second controller for the new page, and when the old page
/// is disposed it deletes the *new* controller (`GetInstance.delete` with
/// `lateRemove`). The new page is left using disposed `TextEditingController`s.
void showOnly(String route) {
  if (isInStack(route)) {
    Get.until((r) => r.settings.name == route);
  } else {
    Get.offAllNamed(route);
  }
}

/// Starts again from the Startup screen, which then opens Sign In,
/// Onboarding or Home. Use after signing out, deleting the account or when
/// the session ended.
///
/// Don't jump straight to Sign In from a screen that uses `AuthController`
/// (e.g. Profile): Sign In binds `AuthController` again while the old screen
/// still owns it, and GetX 4.6.6 then deletes the *new* one when the old
/// screen is disposed (same bug as in [showOnly]), leaving Sign In with
/// disposed text fields. Startup doesn't use `AuthController`, so the old one
/// is gone before Sign In creates a fresh one.
void restartFromStartup() => Get.offAllNamed(Routes.STARTUP);

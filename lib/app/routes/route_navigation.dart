import 'package:get/get.dart';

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

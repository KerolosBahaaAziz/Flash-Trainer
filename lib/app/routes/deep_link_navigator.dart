import 'package:get/get.dart';

import '../data/services/deep_link_service.dart';

/// GetX implementation of [DeepLinkService]'s navigation (contracts/deep-links.md
/// "Navigation rules").
///
/// Replacing a link screen with another one needs no manual clean-up: on
/// `offNamed` GetX marks the old route's controllers dirty before the new
/// page's binding runs, so the new screen gets a fresh controller with the new
/// token (get 4.6.6 `GetObserver.didReplace` → `GetInstance._insert`).
class DeepLinkNavigator {
  DeepLinkNavigator._();

  static String? currentRoute() => Get.currentRoute;

  static void navigate(DeepLinkNavigation navigation) {
    switch (navigation.mode) {
      case DeepLinkNavigationMode.push:
        Get.toNamed(navigation.route, arguments: navigation.token);
      case DeepLinkNavigationMode.replace:
        Get.offNamed(
          navigation.route,
          arguments: navigation.token,
          preventDuplicates: false,
        );
    }
  }
}

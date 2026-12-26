import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import 'deep_link_parser.dart';

/// Whether to open the link's screen on top of the current one, or replace
/// the current screen (when it is itself a link screen).
enum DeepLinkNavigationMode { push, replace }

/// What [DeepLinkService] asks its `navigate` callback to do
/// (data-model.md `DeepLinkNavigation`).
class DeepLinkNavigation {
  const DeepLinkNavigation({
    required this.mode,
    required this.route,
    required this.token,
  });

  final DeepLinkNavigationMode mode;
  final String route;

  /// Never log or display it.
  final String token;

  @override
  bool operator ==(Object other) =>
      other is DeepLinkNavigation &&
      other.mode == mode &&
      other.route == route &&
      other.token == token;

  @override
  int get hashCode => Object.hash(mode, route, token);

  /// Deliberately omits [token].
  @override
  String toString() => 'DeepLinkNavigation(${mode.name} $route)';
}

/// Receives email links (verify email, reset password) and opens their screen.
///
/// Links can arrive before the app has a navigator (cold start), so the newest
/// one is kept until [markAppReady] is called from `GetMaterialApp.onReady`.
/// After that, links navigate as they arrive (research R3, R4).
class DeepLinkService extends GetxService {
  DeepLinkService({
    required Stream<Uri> links,
    required String? Function() currentRoute,
    required void Function(DeepLinkNavigation navigation) navigate,
  })  : _links = links,
        _currentRoute = currentRoute,
        _navigate = navigate;

  final Stream<Uri> _links;
  final String? Function() _currentRoute;
  final void Function(DeepLinkNavigation navigation) _navigate;

  StreamSubscription<Uri>? _subscription;
  DeepLink? _pending;
  bool _appReady = false;

  static const _linkRoutes = {Routes.VERIFY_EMAIL, Routes.RESET_PASSWORD};

  @override
  void onInit() {
    super.onInit();
    _subscription = _links.listen(_onLink);
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }

  /// Call once the first screen is on screen. Opens a link that arrived
  /// during startup, if any.
  void markAppReady() {
    _appReady = true;
    final pending = _pending;
    _pending = null;
    if (pending != null) _open(pending);
  }

  void _onLink(Uri uri) {
    final link = parseDeepLink(uri);
    if (link == null) {
      debugPrint('[LINK] ignored unrecognised link');
      return;
    }
    debugPrint('[LINK] received ${link.type.host}');
    if (_appReady) {
      _open(link);
    } else {
      _pending = link; // the newest link wins
    }
  }

  void _open(DeepLink link) {
    final route = switch (link.type) {
      DeepLinkType.verifyEmail => Routes.VERIFY_EMAIL,
      DeepLinkType.resetPassword => Routes.RESET_PASSWORD,
    };
    final mode = _linkRoutes.contains(_currentRoute())
        ? DeepLinkNavigationMode.replace
        : DeepLinkNavigationMode.push;
    _navigate(
      DeepLinkNavigation(mode: mode, route: route, token: link.token),
    );
  }
}

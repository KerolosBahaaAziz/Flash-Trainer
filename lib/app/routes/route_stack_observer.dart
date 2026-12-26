import 'package:flutter/widgets.dart';

/// Keeps the names of the routes currently on the navigator stack, so a
/// screen can ask whether a route (e.g. Sign In) is underneath it. GetX has
/// no public API for this.
class RouteStackObserver extends NavigatorObserver {
  RouteStackObserver._();

  static final RouteStackObserver instance = RouteStackObserver._();

  final List<Route<dynamic>> _stack = [];

  bool contains(String routeName) =>
      _stack.any((route) => route.settings.name == routeName);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.add(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _stack.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (newRoute == null) {
      if (index >= 0) _stack.removeAt(index);
    } else if (index >= 0) {
      _stack[index] = newRoute;
    } else {
      _stack.add(newRoute);
    }
  }
}

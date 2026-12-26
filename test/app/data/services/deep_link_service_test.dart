import 'dart:async';

import 'package:flash_trainer_app_bloc/app/data/services/deep_link_service.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StreamController<Uri> links;
  late List<DeepLinkNavigation> navigations;
  late String? currentRoute;
  late DeepLinkService service;

  Future<void> send(String link) async {
    links.add(Uri.parse(link));
    await Future<void>.delayed(Duration.zero); // let the stream deliver it
  }

  setUp(() {
    links = StreamController<Uri>();
    navigations = [];
    currentRoute = Routes.LOGIN;
    service = DeepLinkService(
      links: links.stream,
      currentRoute: () => currentRoute,
      navigate: navigations.add,
    )..onInit();
  });

  tearDown(() async {
    service.onClose();
    await links.close();
  });

  test('holds a link that arrives before the app is ready', () async {
    await send('flashtrainer://reset-password?token=a');
    expect(navigations, isEmpty);

    service.markAppReady();
    expect(navigations, [
      const DeepLinkNavigation(
        mode: DeepLinkNavigationMode.push,
        route: Routes.RESET_PASSWORD,
        token: 'a',
      ),
    ]);
  });

  test('only the newest of several early links is opened', () async {
    await send('flashtrainer://reset-password?token=old');
    await send('flashtrainer://verify-email?token=new');
    service.markAppReady();

    expect(navigations.single.route, Routes.VERIFY_EMAIL);
    expect(navigations.single.token, 'new');
  });

  test('a link after the app is ready opens at once', () async {
    service.markAppReady();
    await send('flashtrainer://verify-email?token=v');

    expect(navigations.single.mode, DeepLinkNavigationMode.push);
    expect(navigations.single.route, Routes.VERIFY_EMAIL);
  });

  test('replaces the current screen when it is a link screen', () async {
    service.markAppReady();
    currentRoute = Routes.RESET_PASSWORD;
    await send('flashtrainer://reset-password?token=b');

    expect(navigations.single.mode, DeepLinkNavigationMode.replace);
    expect(navigations.single.token, 'b');
  });

  test('ignores an unrecognised link', () async {
    service.markAppReady();
    await send('flashtrainer://admin?token=x');
    await send('flashtrainer://reset-password');

    expect(navigations, isEmpty);
  });

  test('markAppReady with nothing pending does nothing', () {
    service.markAppReady();
    expect(navigations, isEmpty);
  });

  test('a navigation never prints its token', () {
    const navigation = DeepLinkNavigation(
      mode: DeepLinkNavigationMode.push,
      route: Routes.RESET_PASSWORD,
      token: 'secret',
    );
    expect(navigation.toString(), isNot(contains('secret')));
  });
}

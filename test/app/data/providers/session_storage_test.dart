import 'package:flash_trainer_app_bloc/app/data/providers/session_storage.dart';
import 'package:flash_trainer_app_bloc/app/data/values/keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionStorage storage;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storage = SessionStorage();
  });

  test('saveTokens stores both tokens', () async {
    await storage.saveTokens(accessToken: 'a1', refreshToken: 'r1');

    expect(await storage.readAccessToken(), 'a1');
    expect(await storage.readRefreshToken(), 'r1');
    expect(await storage.hasSession(), isTrue);
  });

  test('saveTokens replaces the previous pair', () async {
    FlutterSecureStorage.setMockInitialValues({
      AppKeys.accessToken: 'old-a',
      AppKeys.refreshToken: 'old-r',
    });
    storage = SessionStorage();

    await storage.saveTokens(accessToken: 'new-a', refreshToken: 'new-r');

    expect(await storage.readAccessToken(), 'new-a');
    expect(await storage.readRefreshToken(), 'new-r');
  });

  test('clear removes both tokens', () async {
    await storage.saveTokens(accessToken: 'a1', refreshToken: 'r1');

    await storage.clear();

    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
    expect(await storage.hasSession(), isFalse);
  });

  test('no saved session', () async {
    expect(await storage.hasSession(), isFalse);
    expect(await storage.readRefreshToken(), isNull);
  });
}

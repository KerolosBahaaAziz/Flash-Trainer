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

  test('startSession stores both tokens', () async {
    await storage.startSession(accessToken: 'a1', refreshToken: 'r1');

    expect(await storage.readAccessToken(), 'a1');
    expect(await storage.readRefreshToken(), 'r1');
    expect(await storage.hasSession(), isTrue);
  });

  test('a renewal of the current session replaces the pair', () async {
    FlutterSecureStorage.setMockInitialValues({
      AppKeys.accessToken: 'old-a',
      AppKeys.refreshToken: 'old-r',
    });
    storage = SessionStorage();

    final saved = await storage.saveRenewedTokens(
        generation: storage.generation,
        accessToken: 'new-a',
        refreshToken: 'new-r');

    expect(saved, isTrue);
    expect(await storage.readAccessToken(), 'new-a');
    expect(await storage.readRefreshToken(), 'new-r');
  });

  test('clear removes both tokens', () async {
    await storage.startSession(accessToken: 'a1', refreshToken: 'r1');

    await storage.clear();

    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
    expect(await storage.hasSession(), isFalse);
  });

  test('no saved session', () async {
    expect(await storage.hasSession(), isFalse);
    expect(await storage.readRefreshToken(), isNull);
  });

  test('a renewal that finishes after sign-out saves nothing', () async {
    await storage.startSession(accessToken: 'a1', refreshToken: 'r1');
    final sentIn = storage.generation;

    await storage.clear(); // sign-out while the renewal was running

    expect(
        await storage.saveRenewedTokens(
            generation: sentIn, accessToken: 'a2', refreshToken: 'r2'),
        isFalse);
    expect(await storage.hasSession(), isFalse);
  });

  test("an old session's renewal doesn't overwrite a new sign-in", () async {
    await storage.startSession(accessToken: 'a-A', refreshToken: 'r-A');
    final sentIn = storage.generation;
    await storage.clear();
    await storage.startSession(accessToken: 'a-B', refreshToken: 'r-B');

    await storage.saveRenewedTokens(
        generation: sentIn, accessToken: 'a-A2', refreshToken: 'r-A2');

    expect(await storage.readAccessToken(), 'a-B');
  });

  test("clearIfCurrent leaves a newer session alone", () async {
    await storage.startSession(accessToken: 'a-A', refreshToken: 'r-A');
    final sentIn = storage.generation;
    await storage.startSession(accessToken: 'a-B', refreshToken: 'r-B');

    expect(await storage.clearIfCurrent(sentIn), isFalse);
    expect(await storage.readAccessToken(), 'a-B');
    expect(await storage.clearIfCurrent(storage.generation), isTrue);
    expect(await storage.hasSession(), isFalse);
  });

  test('a renewal racing a sign-out never restores the old session', () async {
    await storage.startSession(accessToken: 'a1', refreshToken: 'r1');
    final sentIn = storage.generation;

    // Both start at once; whichever order they run in, no session is left.
    await Future.wait([
      storage.saveRenewedTokens(
          generation: sentIn, accessToken: 'a2', refreshToken: 'r2'),
      storage.clear(),
    ]);

    expect(await storage.hasSession(), isFalse);
  });

  test('knows which session a token belongs to', () async {
    await storage.startSession(accessToken: 'a-A', refreshToken: 'r-A');
    final sessionA = storage.generation;
    expect(storage.generationOf('a-A'), sessionA);

    await storage.saveRenewedTokens(
        generation: sessionA, accessToken: 'a-A2', refreshToken: 'r-A2');
    expect(storage.generationOf('a-A2'), sessionA);

    await storage.clear();
    await storage.startSession(accessToken: 'a-B', refreshToken: 'r-B');
    expect(storage.generationOf('a-A'), isNull); // from a past session
    expect(storage.generationOf('a-A2'), isNull);
    expect(storage.generationOf('a-B'), storage.generation);
  });

  test('a token saved before this app run belongs to the current session',
      () async {
    FlutterSecureStorage.setMockInitialValues({
      AppKeys.accessToken: 'saved-a',
      AppKeys.refreshToken: 'saved-r',
    });
    storage = SessionStorage();

    expect(storage.generationOf('saved-a'), isNull); // not read yet
    await storage.readAccessToken();
    expect(storage.generationOf('saved-a'), storage.generation);
  });
}

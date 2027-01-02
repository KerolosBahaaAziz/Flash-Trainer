import 'dart:async';

import 'package:flash_trainer_app_bloc/app/data/network/api_exception.dart';
import 'package:flash_trainer_app_bloc/app/data/providers/session_storage.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/controller/auth_controller.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_tokens.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_user.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/login_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/login_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/register_params.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/register_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/repositories/auth_repository.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/repositories/user_repository.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flash_trainer_app_bloc/app/routes/route_stack_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../modules/auth/fakes.dart';
import '../modules/user/fakes.dart';

/// Registration whose answer never arrives (the server may still have
/// created the account): resend once, and if everything is "taken", sign in
/// with the same details to find out whether the account is ours.
void main() {
  const params = RegisterParams(
    fullName: 'Ada',
    username: 'ada',
    email: 'ada@example.com',
    password: 'secret123',
    passwordConfirmation: 'secret123',
    phone: '01000000000',
    deviceName: 'Test',
    deviceOs: 'Android',
  );
  const user = AuthUser(
      id: 'u1',
      fullName: 'Ada',
      username: 'ada',
      email: 'ada@example.com',
      isEmailVerified: false);
  const tokens = AuthTokens(
      tokenType: 'Bearer', accessToken: 'access', refreshToken: 'refresh');
  const timeout = ApiException(message: 'The server took too long.');
  const allTaken = ApiException(
    message: 'Already in use.',
    statusCode: 409,
    code: 'USER_IDENTITY_TAKEN',
    details: [
      ApiErrorDetail(code: 'USER_EMAIL_TAKEN', field: 'email'),
      ApiErrorDetail(code: 'USER_USERNAME_TAKEN', field: 'username'),
      ApiErrorDetail(code: 'USER_PHONE_TAKEN', field: 'phone'),
    ],
  );

  late FakeAuthRepository auth;
  late List<String> calls;
  late List<Object> registerAnswers;
  late List<Object> loginAnswers;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    FlutterSecureStorage.setMockInitialValues({});
    calls = [];
    registerAnswers = [];
    loginAnswers = [];
    Future<T> answer<T>(List<Object> answers) async {
      final next = answers.removeAt(0);
      if (next is Exception) throw next;
      return next as T;
    }

    auth = FakeAuthRepository()
      ..onRegister = (RegisterParams p) {
        calls.add('register');
        return answer<RegisterResult>(registerAnswers);
      }
      ..onLogin = (LoginParams p) {
        calls.add('login ${p.identifier} ${p.password}');
        return answer<LoginResult>(loginAnswers);
      };
    Get.put<SessionStorage>(SessionStorage(), permanent: true);
    Get.put<AuthRepository>(auth, permanent: true);
    Get.put<UserRepository>(
        FakeUserRepository()..onGetCurrentUser = () async => emptyAccount,
        permanent: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('PonnamKarthik/fluttertoast'),
      (_) async => true,
    );
  });

  Future<AuthController> openRegister(WidgetTester tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      if (text.contains('overflowed') ||
          text.contains('ink splashes may be invisible')) {
        return;
      }
      original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => GetMaterialApp(
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
        navigatorObservers: [RouteStackObserver.instance],
      ),
    ));
    await tester.pumpAndSettle();
    Get.toNamed(Routes.REGISTER);
    await tester.pumpAndSettle();
    return Get.find<AuthController>();
  }

  /// testWidgets that lets the toasts' 2 s timers run out at the end.
  void flow(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pump(const Duration(seconds: 3));
    });
  }

  Future<void> expectSignedIn() async {
    expect(Get.currentRoute, Routes.EMAIL_NOT_VERIFIED);
    expect(await SessionStorage().readAccessToken(), 'access');
  }

  flow('no answer, then the resend creates the account', (tester) async {
    registerAnswers = [timeout, RegisterResult(user: user, tokens: tokens)];
    final controller = await openRegister(tester);

    await controller.register(params);
    await tester.pumpAndSettle();

    expect(calls, ['register', 'register']);
    await expectSignedIn();
  });

  flow('no answer, then everything taken and sign-in works: ours',
      (tester) async {
    registerAnswers = [timeout, allTaken];
    loginAnswers = [LoginResult(user: user, tokens: tokens)];
    final controller = await openRegister(tester);

    await controller.register(params);
    await tester.pumpAndSettle();

    expect(calls, ['register', 'register', 'login ada@example.com secret123']);
    await expectSignedIn();
  });

  flow('everything taken but sign-in refused: someone else\'s', (tester) async {
    registerAnswers = [timeout, allTaken];
    loginAnswers = [
      const ApiException(
          message: 'Wrong', statusCode: 401, code: 'AUTH_INVALID_CREDENTIALS'),
    ];
    final controller = await openRegister(tester);

    await controller.register(params);
    await tester.pumpAndSettle();

    expect(Get.currentRoute, Routes.REGISTER);
    expect(controller.registrationUnconfirmed.value, isFalse);
    expect(await SessionStorage().readAccessToken(), isNull);
  });

  flow('only the username taken: not ours, no sign-in attempt', (tester) async {
    registerAnswers = [
      timeout,
      const ApiException(
        message: 'Already in use.',
        statusCode: 409,
        code: 'USER_IDENTITY_TAKEN',
        details: [ApiErrorDetail(code: 'USER_USERNAME_TAKEN')],
      ),
    ];
    final controller = await openRegister(tester);

    await controller.register(params);
    await tester.pumpAndSettle();

    expect(calls, ['register', 'register']);
    expect(Get.currentRoute, Routes.REGISTER);
  });

  flow('still no answer: Try again, which then confirms it', (tester) async {
    registerAnswers = [timeout, timeout, allTaken];
    loginAnswers = [LoginResult(user: user, tokens: tokens)];
    final controller = await openRegister(tester);

    await controller.register(params);
    await tester.pumpAndSettle();
    expect(controller.registrationUnconfirmed.value, isTrue);
    expect(find.text(AppStrings.registrationUnconfirmed), findsOneWidget);

    await tester.ensureVisible(find.text(AppStrings.tryAgain));
    await tester.tap(find.text(AppStrings.tryAgain));
    await tester.pumpAndSettle();

    expect(calls.where((c) => c == 'register'), hasLength(3));
    await expectSignedIn();
  });

  flow('clearing the forms forgets an unconfirmed registration',
      (tester) async {
    registerAnswers = [timeout, timeout];
    final controller = await openRegister(tester);
    await controller.register(params);
    await tester.pumpAndSettle();
    expect(controller.registrationUnconfirmed.value, isTrue);

    controller.clearForms(); // what sign-out does
    await controller.retryUnconfirmedRegistration();

    expect(controller.registrationUnconfirmed.value, isFalse);
    expect(calls, ['register', 'register']); // nothing sent again
  });

  flow('forms cleared while the check is still waiting: nothing comes back',
      (tester) async {
    final pending = Completer<RegisterResult>();
    var registerCalls = 0;
    auth.onRegister = (RegisterParams p) {
      calls.add('register');
      registerCalls++;
      return registerCalls == 1 ? Future.error(timeout) : pending.future;
    };
    final controller = await openRegister(tester);

    final registering = controller.register(params);
    await tester.pump();
    // Someone signs in and out while the check waits.
    controller.clearForms();
    pending.completeError(timeout); // the check then times out
    await registering;
    await tester.pumpAndSettle();

    expect(controller.registrationUnconfirmed.value, isFalse);
    await controller.retryUnconfirmedRegistration();
    expect(calls, ['register', 'register']); // nothing sent again
  });

  flow('forms cleared while the check is waiting: no session is started',
      (tester) async {
    final pending = Completer<RegisterResult>();
    var registerCalls = 0;
    auth.onRegister = (RegisterParams p) {
      registerCalls++;
      return registerCalls == 1 ? Future.error(timeout) : pending.future;
    };
    final controller = await openRegister(tester);

    final registering = controller.register(params);
    await tester.pump();
    controller.clearForms();
    pending.complete(RegisterResult(user: user, tokens: tokens));
    await registering;
    await tester.pumpAndSettle();

    expect(await SessionStorage().readAccessToken(), isNull);
    expect(Get.currentRoute, Routes.REGISTER);
  });
}

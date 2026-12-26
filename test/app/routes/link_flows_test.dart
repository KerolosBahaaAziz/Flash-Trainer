import 'package:flash_trainer_app_bloc/app/data/models/base_response.dart';
import 'package:flash_trainer_app_bloc/app/data/providers/session_storage.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/auth_failure.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/entities/email_verification_result.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/repositories/auth_repository.dart';
import 'package:flash_trainer_app_bloc/app/routes/app_pages.dart';
import 'package:flash_trainer_app_bloc/app/routes/route_stack_observer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../modules/auth/fakes.dart';

/// Drives the real screens, routes and bindings through the email-link flows
/// with a fake backend, to catch navigation / lifecycle bugs (e.g. a text
/// field still using a disposed controller).
void main() {
  late FakeAuthRepository repository;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    repository = FakeAuthRepository()
      ..onForgetPassword =
          (_) async => const BaseResponse(success: true, data: null);
    // Registered first, so AuthBinding's lazyPut for these is ignored.
    Get.put<AuthRepository>(repository, permanent: true);
    Get.put<SessionStorage>(FakeSessionStorage(), permanent: true);

    // Toasts go through a platform channel.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('PonnamKarthik/fluttertoast'),
      (_) async => true,
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // The test font draws every glyph as a wide box, so rows overflow; that
    // is not what these tests check.
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => GetMaterialApp(
          // Start on Sign In, as a signed-out user does.
          initialRoute: Routes.LOGIN,
          getPages: AppPages.routes,
          navigatorObservers: [RouteStackObserver.instance],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openResetLink(WidgetTester tester) async {
    Get.toNamed(Routes.RESET_PASSWORD, arguments: 'tok');
    await tester.pumpAndSettle();
  }

  Future<void> submitNewPassword(WidgetTester tester) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'abcdefg1');
    await tester.enterText(fields.at(1), 'abcdefg1');
    await tester.tap(find.text(AppStrings.saveNewPassword));
    await tester.pumpAndSettle();
  }

  testWidgets('expired reset link → Send a new link → type an email',
      (tester) async {
    repository.onConfirmReset = (_) async =>
        throw const AuthFailure(AuthFailureType.linkExpired, 'expired');
    await pumpApp(tester);
    await openResetLink(tester);
    await submitNewPassword(tester);

    expect(find.text(AppStrings.resetLinkExpired), findsOneWidget);
    await tester.tap(find.text(AppStrings.sendNewLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.sendResetLink), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset success → Sign In → type', (tester) async {
    repository.onConfirmReset = (_) async {};
    await pumpApp(tester);
    await openResetLink(tester);
    await submitNewPassword(tester);

    expect(Get.currentRoute, Routes.LOGIN);
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3)); // let the toast timer finish
  });

  testWidgets('Forgot Password → link sent → Back to sign in → type',
      (tester) async {
    await pumpApp(tester);
    Get.toNamed(Routes.FORGET_PASSWORD);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.tap(find.text(AppStrings.sendResetLink));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.backToSignIn));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.LOGIN);
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('verify link while signed out → Sign In → type', (tester) async {
    repository.onConfirmEmail = (_) async => const EmailVerificationResult(
          isEmailVerified: true,
          alreadyVerified: false,
        );
    await pumpApp(tester);
    Get.toNamed(Routes.VERIFY_EMAIL, arguments: 'tok');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(Get.currentRoute, Routes.LOGIN);
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Forgot Password → reset link over it → expired → Send a new link',
      (tester) async {
    repository.onConfirmReset =
        (_) async => throw const AuthFailure(AuthFailureType.linkUsed, 'used');
    await pumpApp(tester);
    Get.toNamed(Routes.FORGET_PASSWORD);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.tap(find.text(AppStrings.sendResetLink));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.checkYourEmail), findsOneWidget);

    await openResetLink(tester);
    await submitNewPassword(tester);
    await tester.tap(find.text(AppStrings.sendNewLink));
    await tester.pumpAndSettle();

    // Back on the same Forgot Password screen, form shown again.
    expect(Get.currentRoute, Routes.FORGET_PASSWORD);
    expect(find.text(AppStrings.sendResetLink), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'other@example.com');
    await tester.pumpAndSettle();

    Get.back();
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.LOGIN);
    await tester.enterText(find.byType(TextField).first, 'user@example.com');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

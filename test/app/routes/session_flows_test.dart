import 'dart:async';

import 'package:flash_trainer_app_bloc/app/data/providers/session_storage.dart';
import 'package:flash_trainer_app_bloc/app/data/values/keys.dart';
import 'package:flash_trainer_app_bloc/app/data/values/strings.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/domain/repositories/auth_repository.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/user_account.dart';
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

/// Real screens, routes and bindings with a fake backend: signing out must
/// leave Sign In with working text fields (GetX controller lifecycle).
void main() {
  late FakeUserRepository users;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    FlutterSecureStorage.setMockInitialValues({
      AppKeys.accessToken: 'access',
      AppKeys.refreshToken: 'refresh',
    });
    users = FakeUserRepository()
      ..onGetCurrentUser = () async => verifiedNotOnboarded;
    // Registered first, so the bindings' lazyPut for these is ignored.
    Get.put<SessionStorage>(SessionStorage(), permanent: true);
    Get.put<AuthRepository>(FakeAuthRepository(), permanent: true);
    Get.put<UserRepository>(users, permanent: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('PonnamKarthik/fluttertoast'),
      (_) async => true,
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exceptionAsString();
      // Test-font overflow and the app's existing grey ListTile rows are
      // not what these tests check.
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
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => GetMaterialApp(
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,
          navigatorObservers: [RouteStackObserver.instance],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> expectWorkingSignIn(WidgetTester tester) async {
    expect(Get.currentRoute, Routes.LOGIN);
    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'ada');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('Profile → Logout → Sign In has working fields', (tester) async {
    await pumpApp(tester);
    expect(Get.currentRoute, Routes.ONBOARDING);

    Get.toNamed(Routes.PROFILE);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Logout').first);
    await tester.tap(find.text('Logout').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout').last); // confirm in the dialog
    await tester.pumpAndSettle();

    await expectWorkingSignIn(tester);
  });

  testWidgets('Verify email → Sign out → Sign In has working fields',
      (tester) async {
    users.onGetCurrentUser = () async => emptyAccount; // unverified
    await pumpApp(tester);
    expect(Get.currentRoute, Routes.EMAIL_NOT_VERIFIED);

    await tester.tap(find.text(AppStrings.signOut));
    await tester.pumpAndSettle();

    await expectWorkingSignIn(tester);
  });

  testWidgets('Back is ignored while Edit Profile is saving', (tester) async {
    final save = Completer<UserAccount>();
    users.onUpdateProfile = (_) => save.future;
    await pumpApp(tester);
    Get.toNamed(Routes.PROFILE);
    await tester.pumpAndSettle();
    Get.toNamed(Routes.EDIT_PROFILE, arguments: fullAccount);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'New Name');
    await tester.ensureVisible(find.text(AppStrings.saveChanges));
    await tester.tap(find.text(AppStrings.saveChanges));
    await tester.pump();

    // The spinner never settles, so pump fixed times while saving.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.binding.handlePopRoute(); // system back
    await tester.pump(const Duration(milliseconds: 500));
    expect(Get.currentRoute, Routes.EDIT_PROFILE);

    save.complete(fullAccount);
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.PROFILE); // only Edit Profile closed
    await tester.pump(const Duration(seconds: 3)); // toast timer
  });
}

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/data/errors/errors.dart';
import 'app/data/network/auth_session_interceptor.dart';
import 'app/data/network/dio_client.dart';
import 'app/data/providers/session_storage.dart';
import 'app/data/services/bluetooth_services.dart';
import 'app/data/services/deep_link_service.dart';
import 'app/data/services/storage_services.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/deep_link_navigator.dart';
import 'app/data/values/strings.dart';
import 'app/routes/route_navigation.dart';
import 'app/routes/route_stack_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  const SystemUiOverlayStyle(statusBarColor: Colors.transparent);
  await GetStorage.init();
  await Get.putAsync(() => StorageServices().init());
  registerNetwork();
  Get.put<FlashTrainerBluetoothServices>(FlashTrainerBluetoothServices());
  // Created before runApp so the link that cold-started the app is not missed.
  // Links open once the Startup screen has chosen the first screen.
  Get.put<DeepLinkService>(
    DeepLinkService(
      links: AppLinks().uriLinkStream,
      currentRoute: DeepLinkNavigator.currentRoute,
      navigate: DeepLinkNavigator.navigate,
    ),
  );
  runApp(const MyApp());
}

/// One HTTP client for the whole app, so every signed-in request shares the
/// same session renewal (only one token refresh may run at a time).
void registerNetwork() {
  final session = Get.put<SessionStorage>(SessionStorage(), permanent: true);
  Get.put<DioClient>(
    DioClient(interceptors: [
      AuthSessionInterceptor(
        storage: session,
        plainDio: DioClient().dio,
        onSessionEnded: () {
          AppErrorMsg.toastInfo(msg: AppStrings.sessionEnded);
          showOnly(Routes.LOGIN);
        },
      ),
    ]),
    permanent: true,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) => GetMaterialApp(
        title: "Flash Trainer",
        debugShowCheckedModeBanner: false,
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
        // No Android "stretch" when a screen is scrolled past its end.
        scrollBehavior:
            const MaterialScrollBehavior().copyWith(overscroll: false),
        // Lets Forgot Password's "Back to sign in" see if Sign In is underneath.
        navigatorObservers: [RouteStackObserver.instance],
      ),
    );
  }
}

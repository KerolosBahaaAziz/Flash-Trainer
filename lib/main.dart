import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'app/data/services/bluetooth_services.dart';
import 'app/data/services/deep_link_service.dart';
import 'app/data/services/storage_services.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/deep_link_navigator.dart';
import 'app/routes/route_stack_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  const SystemUiOverlayStyle(statusBarColor: Colors.transparent);
  await GetStorage.init();
  await Get.putAsync(() => StorageServices().init());
  Get.put<FlashTrainerBluetoothServices>(FlashTrainerBluetoothServices());
  // Created before runApp so the link that cold-started the app is not missed.
  Get.put<DeepLinkService>(
    DeepLinkService(
      links: AppLinks().uriLinkStream,
      currentRoute: DeepLinkNavigator.currentRoute,
      navigate: DeepLinkNavigator.navigate,
    ),
  );
  runApp(const MyApp());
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
        // Lets Forgot Password's "Back to sign in" see if Sign In is underneath.
        navigatorObservers: [RouteStackObserver.instance],
        // First frame drawn: open a link that arrived during startup.
        onReady: () => Get.find<DeepLinkService>().markAppReady(),
      ),
    );
  }
}

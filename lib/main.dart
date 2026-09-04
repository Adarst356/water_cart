

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:water_kart/route/app_pages.dart';
import 'package:water_kart/route/app_routes.dart';

import 'AdsService.dart';
import 'core/common_controller.dart';
import 'core/constants/app_constants.dart';
import 'core/managers/storage_manager.dart';
import 'core/network/api_client.dart';
import 'core/services/ad_mob_service.dart';
import 'core/services/location_service.dart';
import 'core/services/unity_ads_service.dart';
import 'core/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
/*
  await AdsService.instance.init();
*/
 /* await AdMobService.init();
  await UnityAdsService.init();*/
  await StorageManager.init();

  await Supabase.initialize(
    url: BASE_URL,
    anonKey: ANNOKEY,
  );
  Get.lazyPut(() => CommonController(), fenix: true);
  Get.lazyPut(() => ApiClient(), fenix: true);
  Get.put(LocationService());
  AdMobService.loadAppOpenAd();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    final isLoggedIn = CommonController.to.loadLoginUserData();
    TextTheme textTheme = createTextTheme(context, "ABeeZee", "Agbalumo");
    MaterialTheme theme = MaterialTheme(textTheme);
    return GetMaterialApp(
      title: 'Water Kart',
      theme: theme.light(),
      darkTheme: theme.dark(),
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      getPages: AppPages.pages,
      initialRoute: isLoggedIn ? AppRoutes.dashboard : AppRoutes.onboarding,
    );
  }
}


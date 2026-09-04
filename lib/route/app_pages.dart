import 'package:get/get.dart';
import 'package:water_kart/modules/auth/signup/signup_screen.dart';
import 'package:water_kart/modules/dashboard/add_cart/add_cart_screen.dart';
import 'package:water_kart/modules/dashboard/orders/details/my_order_details_screen.dart';
import 'package:water_kart/modules/dashboard/saved_address/saved_address_controller.dart';
import 'package:water_kart/modules/dashboard/search/search_screen.dart';
import 'package:water_kart/modules/dashboard/subscription/subscription_controller.dart';
import 'package:water_kart/modules/dashboard/wallet/wallet_controller.dart';
import 'package:water_kart/modules/dashboard/wallet/wallet_screen.dart';
import 'package:water_kart/modules/dashboard/water_details/water_details_controller.dart';

import '../modules/auth/data/auth_repo.dart';
import '../modules/auth/login/login_controller.dart';
import '../modules/auth/login/login_screen.dart';
import '../modules/auth/signup/signup_controller.dart';
import '../modules/dashboard/dashboard_controller.dart';
import '../modules/dashboard/dashboard_screen.dart';
import '../modules/dashboard/data/repo/dashboard_repo.dart';
import '../modules/dashboard/order_summary/order_summary_controller.dart';
import '../modules/dashboard/order_summary/order_summary_screen.dart';
import '../modules/dashboard/order_summary/order_success_screen.dart';
import '../modules/dashboard/orders/details/orders_controller.dart';
import '../modules/dashboard/refer_and_earn/refer_and_earn_controller.dart';
import '../modules/dashboard/refer_and_earn/refer_and_earn_screen.dart';
import '../modules/dashboard/saved_address/saved_address_screen.dart';
import '../modules/dashboard/subscription/subscriptions_screen.dart';
import '../modules/dashboard/water_details/water_details_screen.dart';
import '../modules/onboarding/onboarding_screen.dart';
import 'app_routes.dart';

/// @Created by akash on 08-12-2025.
/// Know more about author at https://akash.cloudemy.in

import '../modules/dashboard/support/support_screen.dart';
import '../modules/dashboard/support/support_screen_controller.dart';

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [
    GetPage(name: AppRoutes.onboarding, page: () => OnboardingScreen()),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginScreen(),
      binding: BindingsBuilder(() {
          Get.lazyPut(() => AuthRepo());
        Get.lazyPut(() => LoginController(repo: Get.find()));
      }),
    ), GetPage(
      name: AppRoutes.signup,
      page: () => SignUpScreen(),
      binding: BindingsBuilder(() {
          Get.lazyPut(() => AuthRepo());
        Get.lazyPut(() => SignUpController(repo: Get.find()));
      }),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => DashboardScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => DashboardRepo());
        Get.lazyPut(() => DashboardController(repo: Get.find()));
      }),
    ),
    GetPage(
      name: AppRoutes.waterDetails,
      page: () => WaterDetailsScreen(),
      binding: BindingsBuilder(() {
         Get.lazyPut(() => DashboardRepo());
        Get.lazyPut(() => WaterDetailsController(repo: Get.find()));
      }),
    ),
    GetPage(
      name: AppRoutes.subscription,
      page: () => WaterSubscriptionScreen(),
      binding: BindingsBuilder(() {
       //  Get.lazyPut(() => DashboardRepo());
        Get.lazyPut(() => SubscriptionController(/*repo: Get.find()*/));
      }),
    ),
    GetPage(
      name: AppRoutes.myOrderDetails,
      page: () => MyOrderDetailsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrdersController());
      }),
    ),
    GetPage(
      name: AppRoutes.wallet,
      page: () => WalletPaymentScreen(),
      binding: BindingsBuilder(() {
       //  Get.lazyPut(() => DashboardRepo());
        Get.lazyPut(() => WalletPaymentController(/*repo: Get.find()*/));
      }),
    ),
    GetPage(
      name: AppRoutes.savedAddress,
      page: () => SavedAddressesScreen(),
      binding: BindingsBuilder(() {
    Get.lazyPut(() => SavedAddressController());
      }),
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => SearchScreen(),
      binding: BindingsBuilder(() {
       //  Get.lazyPut(() => DashboardRepo());
      Get.lazyPut(() => DashboardController(repo: Get.find()));
      }),
    ), GetPage(
      name: AppRoutes.addCart,
      page: () => AddCartScreen(),
      binding: BindingsBuilder(() {
       //  Get.lazyPut(() => DashboardRepo());
      Get.lazyPut(() => DashboardController(repo: Get.find()));
      }),
    ),
    GetPage(
      name: AppRoutes.orderSummary,
      page: () => OrderSummaryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SavedAddressController());
        Get.lazyPut(() => OrderSummaryController());
      }),
    ),
    GetPage(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessScreen(),
    ),
    GetPage(
      name: AppRoutes.referAndEarn,
      page: () => const ReferAndEarnScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ReferAndEarnController());
      }),
    ),
    GetPage(
      name: AppRoutes.support,
      page: () => const SupportScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SupportScreenController());
      }),
    ),
  ];
}

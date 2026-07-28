import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/utils/extensions.dart';

import '../../core/widgets/bottom_nav.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    DateTime? lastBackPressed;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;

        if (controller.selectedIndex.value != 0) {
          controller.changeTab(0);
          return;
        }

        final now = DateTime.now();

        if (lastBackPressed == null ||
            now.difference(lastBackPressed!) >
                const Duration(seconds: 2)) {
          lastBackPressed = now;

          Get.snackbar(
            "Exit",
            "Press back again to exit",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: context.colorScheme.inverseSurface,
            colorText: context.colorScheme.surface,
          );

          return;
        }

        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,

        body: Obx(
              () => IndexedStack(
            index: controller.selectedIndex.value,
            children: controller.pages,
          ),
        ),

        bottomNavigationBar: Obx(
              () => ReusableBottomNav(
            currentIndex: controller.selectedIndex.value,
            onChanged: controller.changeTab,
                items: const [
                  BottomNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: "Home",
                  ),
                  BottomNavItem(
                    icon: Icons.search_outlined,
                    activeIcon: Icons.search,
                    label: "Search",
                  ),
                  BottomNavItem(
                    icon: Icons.shopping_cart_outlined,
                    activeIcon: Icons.shopping_cart,
                    label: "Cart",
                  ),
                  BottomNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: "Profile",
                  ),
                ],
          ),
        ),
      ),
    );
  }
}
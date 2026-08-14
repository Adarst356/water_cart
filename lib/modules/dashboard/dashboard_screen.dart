import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/utils/extensions.dart';

import '../../core/widgets/bottom_nav.dart';
import 'dashboard_controller.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
/// Refactored for adaptive layouts (Tablet Navigation Rail support).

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
        body: Row(
          children: [
            // If tablet and landscape, show Navigation Rail instead of Bottom Nav
            if (context.isTabletDevice && context.isLandscapeMode)
              Obx(() => _buildNavigationRail(context)),

            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.selectedIndex.value,
                  children: controller.pages,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: (context.isTabletDevice && context.isLandscapeMode)
            ? null
            : Obx(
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

  Widget _buildNavigationRail(BuildContext context) {
    return NavigationRail(
      selectedIndex: controller.selectedIndex.value,
      onDestinationSelected: controller.changeTab,
      labelType: NavigationRailLabelType.all,
      backgroundColor: context.colorScheme.surfaceContainerLowest,
      selectedIconTheme: IconThemeData(color: context.colorScheme.primary),
      unselectedIconTheme: IconThemeData(color: context.colorScheme.outline),
      selectedLabelTextStyle: TextStyle(
        color: context.colorScheme.primary,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
      unselectedLabelTextStyle: TextStyle(
        color: context.colorScheme.outline,
        fontSize: 12,
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text("Home"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.search_outlined),
          selectedIcon: Icon(Icons.search),
          label: Text("Search"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.shopping_cart_outlined),
          selectedIcon: Icon(Icons.shopping_cart),
          label: Text("Cart"),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text("Profile"),
        ),
      ],
    );
  }
}

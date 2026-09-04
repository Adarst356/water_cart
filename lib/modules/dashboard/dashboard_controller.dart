import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:water_kart/core/services/location_service.dart';
import 'package:water_kart/modules/dashboard/profile/profile_screen.dart';
import 'package:water_kart/modules/dashboard/search/search_screen.dart';
import '../../core/common_controller.dart';
import '../../core/network/ui_state.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/extensions.dart';
import 'add_cart/add_cart_screen.dart';
import 'data/model/add_cart_model.dart';
import 'data/model/add_flash_sale_model.dart';
import 'data/model/product_list_model.dart';
import 'data/repo/dashboard_repo.dart';
import 'home/home_screen.dart';

class DashboardController extends GetxController {
  final DashboardRepo repo;

  DashboardController({required this.repo,});

  final selectedIndex = 0.obs;
  final userName = ''.obs;
  final mobileNumber = ''.obs;
  final deliveryAddress = ''.obs;
  final deliveryMobile = ''.obs;
  final deliveryCity = ''.obs;
  final searchController = TextEditingController();
  final suppliersState = UiState<List<SupplierModel>>.none().obs;
  final cartState = UiState<List<CartModel>>.none().obs;
  final activeFlashSale = Rxn<FlashSale>();
  final flashSaleRemaining = '00:00:00'.obs;
  Timer? _flashSaleTimer;

  final supabase = Supabase.instance.client;
  final couponController = TextEditingController();
  final appliedCoupon = Rxn<Map<String, dynamic>>();
  final couponError = RxnString();
  final location = 'Select Location'.obs;
  final availableCoupons = <Map<String, dynamic>>[].obs;
  final filteredCoupons = <Map<String, dynamic>>[].obs;
  final pages = [
    const HomeScreen(),
    const SearchScreen(),
    const AddCartScreen(),
    const ProfileScreen(),
  ];

  RxInt currentBanner = 0.obs;

  final banners = [
    "assets/images/water_deliver.png",
    "assets/images/water_supply.png",
    "assets/images/water_supply.png",
  ];

  RxInt selectedCategory = 0.obs;

  final categories = [
    '20L Cans',
  ];

  // --- Unique Feature: Hydration Tracker ---
  final dailyGoal = 4000.obs; // in ml
  final consumedWater = 1200.obs; // in ml
  final waterPoints = 450.obs; // Loyalty points

  final List<String> hydrationFacts = [
    "Water increases your energy and relieves fatigue.",
    "Drinking water helps you lose weight.",
    "Water flushes out toxins from your body.",
    "Proper hydration improves skin complexion.",
    "Water boosts your immune system.",
    "Hydration prevents headaches and cramps.",
  ];
  final currentFactIndex = 0.obs;
  
  void nextFact() {
    currentFactIndex.value = (currentFactIndex.value + 1) % hydrationFacts.length;
  }
  
  void logWater(int amountMl) {
    consumedWater.value += amountMl;
    if (consumedWater.value > dailyGoal.value) {
      Get.snackbar(
        "Goal Reached! 🥳",
        "Great job! You have exceeded your daily hydration goal.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue.withOpacity(0.9),
        colorText: Colors.white,
      );
    }
  }

  void changeTab(int index) {
    selectedIndex.value = index;
    update();
  }

  @override
  void onReady() {
    super.onReady();
    final user = CommonController.to.userData.value;
    userName.value = user?.name ?? '';
    mobileNumber.value = user?.mobile ?? '';
    
    loadSuppliers();
    loadCart();
    loadAvailableCoupons();
    loadFlashSale();
    
    // Initialize location fetching
    LocationService.to.initLocation();
    
    // Set initial location if already available
    if (LocationService.to.currentLocation.value != null) {
      final loc = LocationService.to.currentLocation.value!;
      location.value = loc.shortAddress.isNotEmpty ? loc.shortAddress : "Location Found";
    }

    // Listen for future location updates
    ever(LocationService.to.currentLocation, (loc) {
      if (loc != null) {
        location.value = loc.shortAddress.isNotEmpty ? loc.shortAddress : "Location Found";
      }
    });

    couponController.addListener(() {
      filterCoupons(couponController.text);
    });
    
    userName.value = CommonController.to.userData.value?.name ?? '';
    mobileNumber.value = CommonController.to.userData.value?.mobile ?? '';
  }
  void updateDeliveryAddress({
    required String address,
    required String mobile,
    required String city,
  }) {
    deliveryAddress.value = address;
    deliveryMobile.value = mobile;
    deliveryCity.value = city;
  }
  void searchSuppliers(String keyword) async {
    suppliersState.value = UiState.loading();

    try {
      final result = await repo.searchSuppliers(keyword);

      suppliersState.value = UiState.success(result);
    } catch (e) {
      suppliersState.value = UiState.error(e.toString());
    }
  }

  Future<void> loadSuppliers() async {
    suppliersState.value = UiState.loading();
    try {
      final result = await repo.getSuppliers();
      suppliersState.value = UiState.success(result);
    } catch (e) {
      suppliersState.value = UiState.error(e.toString());
    }
  }

  Future<void> loadCart({bool silent = false}) async {
    if (!silent) cartState.value = UiState.loading();

    try {
      final result = await repo.getCartItems();
      cartState.value = UiState.success(result);
    } catch (e) {
      if (!silent) cartState.value = UiState.error(e.toString());
    }
  }

  Future<void> addToCart(CartModel item) async {
    try {
      await repo.addToCart(item);

      final current = cartState.value.maybeWhen(
        success: (data) => data,
        orElse: () => <CartModel>[],
      );

      final updated = [...current, item];

      cartState.value = UiState.success(updated);

      Get.snackbar(
        "Success",
        "Added to Cart",
        backgroundColor: Get.context?.customColors.success ?? Colors.green,
        colorText: Get.context?.customColors.onSuccess ?? Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      changeTab(2); // Auto switch to Cart tab
    } catch (e) {
      // If we failed, let's refresh to be sure
      loadCart(silent: true);

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Get.context?.colorScheme.error ?? Colors.red,
        colorText: Get.context?.colorScheme.onError ?? Colors.white,
      );
    }
  }
  Future<void> removeFromCart(String id) async {
    try {
      await repo.removeFromCart(id);

      final current = cartState.value.maybeWhen(
        success: (data) => data,
        orElse: () => <CartModel>[],
      );

      final updated = current
          .where((e) => e.id != id)
          .toList();

      cartState.value = UiState.success(updated);
    } catch (e) {
      loadCart(silent: true);
    }
  }

  Future<void> updateCartItemQuantity(String id, int newQuantity) async {
    if (newQuantity < 1) {
      await removeFromCart(id);
      return;
    }
    
    // Optimistic update
    final current = cartState.value.maybeWhen(
      success: (data) => data,
      orElse: () => <CartModel>[],
    );
    
    final updatedList = current.map((e) {
      if (e.id == id) return e.copyWith(quantity: newQuantity);
      return e;
    }).toList();
    
    cartState.value = UiState.success(updatedList);

    try {
      await repo.updateCartQuantity(id, newQuantity);
      // Sync with server silently
      await loadCart(silent: true);
    } catch (e) {
      // Revert on error
      loadCart(silent: true);
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Get.context?.colorScheme.error ?? Colors.red,
        colorText: Get.context?.colorScheme.onError ?? Colors.white,
      );
    }
  }

  void incrementCartItem(CartModel item) {
    if (item.id == null) return;
    updateCartItemQuantity(item.id!, item.quantity + 1);
  }

  void decrementCartItem(CartModel item) {
    if (item.id == null) return;
    updateCartItemQuantity(item.id!, item.quantity - 1);
  }

  Future<void> applyCoupon(String code, double itemsTotal) async {
    couponError.value = null;

    if (code.trim().isEmpty) {
      couponError.value = "Enter a coupon code";
      return;
    }

    try {
      final coupon = await repo.getCoupon(code.trim());

      if (coupon == null) {
        appliedCoupon.value = null;
        couponError.value = "Invalid coupon code";
        return;
      }

      final minOrder = (coupon['min_order_amount'] as num?)?.toDouble() ?? 0;
      if (itemsTotal < minOrder) {
        appliedCoupon.value = null;
        couponError.value = "Minimum order ₹${minOrder.round()} required";
        return;
      }

      appliedCoupon.value = coupon;
    } catch (e) {
      appliedCoupon.value = null;
      couponError.value = "Something went wrong";
    }
  }

  void removeCoupon() {
    appliedCoupon.value = null;
    couponController.clear();
    couponError.value = null;
  }

  double calculateCouponDiscount(double itemsTotal) {
    final coupon = appliedCoupon.value;
    if (coupon == null) return 0;

    final type = coupon['discount_type'] as String;
    final value = (coupon['discount_value'] as num).toDouble();

    if (type == 'percent') {
      return itemsTotal * value / 100;
    }
    return value; // flat discount
  }
 /* Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        location.value = "Location Off";
        return;
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        location.value = "Permission Denied";
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        location.value =
        "${place.subLocality ?? ''}, ${place.locality ?? ''}";
      }
    } catch (e) {
      location.value = "Location Error";
      debugPrint("Location Error: $e");
    }
  }*/






  Future<void> loadAvailableCoupons() async {
    try {
      final coupons = await repo.getAvailableCoupons();
      availableCoupons.value = coupons;
    } catch (_) {}
  }

  void filterCoupons(String query) {
    final q = query.trim().toUpperCase();
    if (q.isEmpty) {
      filteredCoupons.clear();
      return;
    }
    filteredCoupons.value = availableCoupons
        .where((c) => (c['code'] as String).toUpperCase().contains(q))
        .toList();
  }

  Future<void> loadFlashSale() async {
    try {
      final sale = await repo.getActiveFlashSale();
      activeFlashSale.value = sale;
      if (sale != null) {
        _startFlashSaleTimer(sale.endAt);
      }
    } catch (e) {
      debugPrint("Error loading flash sale: $e");
    }
  }

  void _startFlashSaleTimer(DateTime endTime) {
    _flashSaleTimer?.cancel();
    _flashSaleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      final difference = endTime.difference(now);

      if (difference.isNegative) {
        timer.cancel();
        activeFlashSale.value = null;
        flashSaleRemaining.value = "00:00:00";
      } else {
        String hours = difference.inHours.toString().padLeft(2, '0');
        String minutes = (difference.inMinutes % 60).toString().padLeft(2, '0');
        String seconds = (difference.inSeconds % 60).toString().padLeft(2, '0');
        flashSaleRemaining.value = "$hours:$minutes:$seconds";
      }
    });
  }

  @override
  void onClose() {
    _flashSaleTimer?.cancel();
    super.onClose();
  }
}
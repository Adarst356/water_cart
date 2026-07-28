import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:water_kart/modules/dashboard/profile/profile_screen.dart';
import 'package:water_kart/modules/dashboard/search/search_screen.dart';
import '../../core/common_controller.dart';
import '../../core/network/ui_state.dart';
import 'add_cart/add_cart_screen.dart';
import 'data/model/add_cart_model.dart';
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
  final supabase = Supabase.instance.client;
  final couponController = TextEditingController();
  final appliedCoupon = Rxn<Map<String, dynamic>>();
  final couponError = RxnString();
  final location = 'Select Location'.obs;
  final availableCoupons = <Map<String, dynamic>>[].obs;
  final filteredCoupons = <Map<String, dynamic>>[].obs;
  StreamSubscription<Position>? _positionStream;
  static const _channel = MethodChannel('com.solution.water_kart/geocoder');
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

  void changeTab(int index) {
    selectedIndex.value = index;
  }

  @override
  void onReady() {
    // TODO: implement onReady
    super.onReady();
    final user = CommonController.to.userData.value;
    userName.value = user?.name ?? '';
    mobileNumber.value = user?.mobile ?? '';
    print("User Name => ${user?.name}");
    print("User Mobile => ${user?.mobile}");
    loadSuppliers();
    loadCart();
    loadAvailableCoupons();
    getCurrentLocation();
    couponController.addListener(() {
      filterCoupons(couponController.text);
    });
    userName.value = CommonController.to.userData.value?.name ?? '';
    userName.value = CommonController.to.userData.value?.mobile ?? '';
    print("FULL USER => ${user?.toJson()}");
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

  Future<void> loadCart() async {
    cartState.value = UiState.loading();

    try {
      final result = await repo.getCartItems();
      cartState.value = UiState.success(result);
    } catch (e) {
      cartState.value = UiState.error(e.toString());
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
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      cartState.value = UiState.error(e.toString());

      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red,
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
          .where((e) => e.id != id)   // <-- productId nahi
          .toList();

      cartState.value = UiState.success(updated);
    } catch (e) {
      cartState.value = UiState.error(e.toString());
    }
  }

  Future<void> updateCartItemQuantity(String id, int newQuantity) async {
    if (newQuantity < 1) {
      await removeFromCart(id);
      return;
    }
    try {
      await repo.updateCartQuantity(id, newQuantity);
      await loadCart();
    } catch (e) {
      Get.snackbar("Error", e.toString(), backgroundColor: Colors.red);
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





  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        location.value = "Location Off";
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        location.value = "Permission Denied";
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      await _updateLocationFromPosition(position);
      _positionStream?.cancel();
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 50, // 50 meter move hone par hi naya update aayega
        ),
      ).listen((pos) async {
        await _updateLocationFromPosition(pos);
      });
    } catch (e) {
      location.value = "Location Error";
      debugPrint("Location Error: $e");
    }
  }

  Future<void> _updateLocationFromPosition(Position position) async {
    try {
      final result = await _channel.invokeMethod<Map>('getNativeAddress', {
        "lat": position.latitude,
        "lng": position.longitude,
      });

      if (result != null) {
        final name = (result["name"] as String?) ?? '';
        final subLocality = (result["subLocality"] as String?) ?? '';
        final locality = (result["locality"] as String?) ?? '';

        final parts = <String>[];
        if (name.isNotEmpty && name != result["street"]) parts.add(name);
        if (subLocality.isNotEmpty) parts.add(subLocality);
        if (locality.isNotEmpty) parts.add(locality);

        location.value = parts.isNotEmpty ? parts.join(', ') : "Location Found";
      }
    } on PlatformException catch (e) {
      debugPrint("Native geocode error: ${e.message}, falling back");
      await _fallbackGeocode(position);
    } on MissingPluginException catch (e) {
      debugPrint("MethodChannel not registered: $e");
      await _fallbackGeocode(position);
    } catch (e) {
      debugPrint("Reverse geocode error: $e");
      await _fallbackGeocode(position);
    }
  }

  Future<void> _fallbackGeocode(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        location.value = "${place.subLocality ?? ''}, ${place.locality ?? ''}";
      }
    } catch (e) {
      debugPrint("Fallback geocode error: $e");
      location.value = "Location Error";
    }
  }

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

  @override
  void onClose() {
    _positionStream?.cancel();
    super.onClose();
  }
}
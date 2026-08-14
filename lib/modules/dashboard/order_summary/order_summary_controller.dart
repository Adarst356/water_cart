import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/services/location_service.dart';
import '../../../core/network/ui_state.dart';
import '../../../route/app_routes.dart';
import '../dashboard_controller.dart';
import '../saved_address/saved_address_controller.dart';
import '../data/model/add_cart_model.dart';
import '../saved_address/data/models/save_address_model.dart';

class OrderSummaryController extends GetxController {
  static OrderSummaryController get to => Get.find();

  final DashboardController dashboardController = Get.find<DashboardController>();
  final SavedAddressController savedAddressController = Get.find<SavedAddressController>();

  RxList<CartModel> cartItems = <CartModel>[].obs;
  Rx<AddressModel?> selectedAddress = Rx<AddressModel?>(null);
  final RxBool isLocationLoading = false.obs;
  final deliveryNoteController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  void _loadData() {
    if (savedAddressController.addresses.isEmpty) {
      savedAddressController.fetchAddresses();
    }
    
    // Bind cart items from dashboard
    ever(dashboardController.cartState, (state) {
      state.whenOrNull(success: (items) => cartItems.assignAll(items));
    });

    dashboardController.cartState.value.whenOrNull(
      success: (items) {
        cartItems.assignAll(items);
      },
    );
    selectedAddress.value = savedAddressController.selectedAddress.value;

    // Listen for changes in selected address
    ever(savedAddressController.selectedAddress, (address) {
      selectedAddress.value = address;
    });
  }

  // --- Item Management ---

  void incrementItem(CartModel item) {
    dashboardController.incrementCartItem(item);
  }

  void decrementItem(CartModel item) {
    dashboardController.decrementCartItem(item);
  }

  void removeItem(CartModel item) {
    if (item.id != null) {
      dashboardController.removeFromCart(item.id!);
    }
  }

  // --- Address & Location ---

  Future<void> useCurrentLocation() async {
    isLocationLoading.value = true;
    try {
      await LocationService.to.initLocation();
      final geo = LocationService.to.currentLocation.value;
      if (geo != null) {
        final currentAddress = AddressModel(
          id: 'temp_current',
          type: 'Current Location',
          houseNo: geo.name ?? '',
          area: geo.subLocality ?? '',
          city: geo.locality ?? '',
          pincode: geo.postalCode ?? '',
          mobile: dashboardController.mobileNumber.value,
          fullAddress: geo.fullAddress,
          isDefault: false,
        );
        selectedAddress.value = currentAddress;
      }
    } catch (e) {
      Get.snackbar("Location Error", "Could not fetch current location");
    } finally {
      isLocationLoading.value = false;
    }
  }

  double get itemsTotal => cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get platformFee => itemsTotal > 0 ? itemsTotal * 0.02 : 0;
  double get discount => dashboardController.calculateCouponDiscount(itemsTotal);
  double get grandTotal => itemsTotal + platformFee - discount;

  final RxString selectedPaymentMethod = 'COD'.obs;
  final List<Map<String, dynamic>> paymentMethods = [
    {'id': 'COD', 'title': 'Cash on Delivery', 'icon': Icons.payments_outlined, 'subtitle': 'Pay when you receive'},
    {'id': 'UPI', 'title': 'UPI / PhonePe / Google Pay', 'icon': Icons.account_balance_wallet_outlined, 'subtitle': 'Pay using any UPI app'},
    {'id': 'CARD', 'title': 'Credit / Debit Card', 'icon': Icons.credit_card_outlined, 'subtitle': 'All cards supported'},
  ];

  void selectPaymentMethod(String id) {
    selectedPaymentMethod.value = id;
  }

  Future<void> placeOrder() async {
    if (cartItems.isEmpty) {
      Get.snackbar("Empty Cart", "Add some items to place an order");
      return;
    }

    if (selectedAddress.value == null) {
      Get.snackbar(
        "Address Required",
        "Please select a delivery address to continue",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    
    // Simulate order placement
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    
    await Future.delayed(const Duration(seconds: 2));
    Get.back(); // Hide loader
    
    // Clear cart after successful order (Assuming successful)
    for (var item in List.from(cartItems)) {
      if (item.id != null) await dashboardController.removeFromCart(item.id!);
    }
    
    Get.offNamed(AppRoutes.orderSuccess);
  }
}

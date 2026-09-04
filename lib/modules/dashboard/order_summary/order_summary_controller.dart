import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:water_kart/core/common_controller.dart';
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

  // --- Subscription & Delivery Slot State ---
  final RxBool isSubscription = false.obs;
  final RxString selectedFrequency = 'Daily'.obs;
  final RxString selectedDuration = '1 Month'.obs;
  final RxString selectedTimeSlot = '06:00 AM - 10:00 AM'.obs;

  final List<String> frequencies = [
    'Daily',
    'Alternate Days',
    'Every 3 Days',
    'Weekly',
  ];

  final List<String> durations = [
    '7 Days',
    '15 Days',
    '1 Month',
    '3 Months',
    'Until Cancelled',
  ];

  final List<Map<String, dynamic>> timeSlots = [
    {
      'id': 'slot_1',
      'time': '06:00 AM - 10:00 AM',
      'label': 'Early Morning',
      'icon': Icons.wb_twilight,
    },
    {
      'id': 'slot_2',
      'time': '10:00 AM - 02:00 PM',
      'label': 'Morning / Noon',
      'icon': Icons.wb_sunny,
    },
    {
      'id': 'slot_3',
      'time': '02:00 PM - 06:00 PM',
      'label': 'Afternoon',
      'icon': Icons.wb_cloudy,
    },
    {
      'id': 'slot_4',
      'time': '06:00 PM - 10:00 PM',
      'label': 'Night',
      'icon': Icons.nights_stay,
    },
  ];

  void toggleSubscription(bool value) {
    isSubscription.value = value;
  }

  void selectFrequency(String freq) {
    selectedFrequency.value = freq;
  }

  void selectDuration(String dur) {
    selectedDuration.value = dur;
  }

  void selectTimeSlot(String time) {
    selectedTimeSlot.value = time;
  }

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
  double get couponDiscount => dashboardController.calculateCouponDiscount(itemsTotal);
  double get subscriptionDiscount => isSubscription.value ? itemsTotal * 0.05 : 0; // 5% extra savings on subscription
  double get discount => couponDiscount + subscriptionDiscount;
  double get grandTotal => (itemsTotal + platformFee - discount).clamp(0, double.infinity);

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
    
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      final userId = currentUser?.id ?? CommonController.to.userData.value?.id;

      final waterName = cartItems.map((e) => e.name).join(', ');
      final shopName = 'WaterKart Supplier';
      final totalQuantity = cartItems.fold(0, (sum, item) => sum + item.quantity);
      final productDiscount = cartItems.fold(0.0, (sum, item) => sum + (item.oldPrice > item.price ? (item.oldPrice - item.price) * item.quantity : 0));

      final orderPayload = {
        if (userId != null) 'user_id': userId,
        'water_name': waterName,
        'shop_name': shopName,
        'quantity': totalQuantity,
        'item_total': itemsTotal,
        'platform_fee': platformFee,
        'product_discount': productDiscount,
        'coupon_discount': couponDiscount,
        'subscription_discount': subscriptionDiscount,
        'grand_total': grandTotal,
        'delivery_address': selectedAddress.value?.fullAddress ?? '',
        'delivery_instruction': deliveryNoteController.text.trim(),
        'is_subscription': isSubscription.value,
        'subscription_frequency': isSubscription.value ? selectedFrequency.value : null,
        'subscription_duration': isSubscription.value ? selectedDuration.value : null,
        'delivery_slot': selectedTimeSlot.value,
        'payment_method': selectedPaymentMethod.value,
        'order_status': 'pending',
      };

      await Supabase.instance.client.from('orders').insert(orderPayload);

      // If it was a subscription, refresh the global subscription state
      if (isSubscription.value) {
        await CommonController.to.fetchActiveSubscription();
      }
    } catch (e) {
      print("Supabase Order Insert Error: $e");
    } finally {
      Get.back(); // Hide loader
    }
    
    // Clear cart after order placement
    for (var item in List.from(cartItems)) {
      if (item.id != null) await dashboardController.removeFromCart(item.id!);
    }
    
    Get.offNamed(AppRoutes.orderSuccess);
  }
}

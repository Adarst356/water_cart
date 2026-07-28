import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/widgets/error_text_widget.dart';
import 'package:water_kart/core/widgets/loader.dart';
import 'package:water_kart/modules/dashboard/dashboard_controller.dart';
import 'package:water_kart/modules/dashboard/data/model/add_cart_model.dart';

import '../../../core/common_controller.dart';
import '../../../core/network/ui_state.dart';
import '../../../core/utils/spacing.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loction_wrapper.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../core/widgets/text_field_with_label.dart';
import '../../../data/models/geo_location.dart';
import '../../../route/app_routes.dart';
import '../saved_address/saved_address_controller.dart';
import '../saved_address/saved_address_screen.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
class AddCartScreen extends GetView<DashboardController> {
  const AddCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Obx(() {
          final state = controller.cartState.value;

          return state.when(
            none: () => const Center(child: Text("No cart data")),
            loading: () => const Center(child: Loader()),
            error: (error) =>ErrorTextWidget(msg: "No Internet Connection"),
            success: (items) {
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/empty_cart.png", height: 220),
                      const SizedBox(height: 16),
                      const Text(
                        "Your Cart is Empty",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }
              final itemsTotal = items.fold<double>(
                0,
                (sum, item) => sum + (item.price * item.quantity),
              );

              final totalQuantity = items.fold<int>(
                0,
                (sum, item) => sum + item.quantity,
              );

              /// ✅ 2% platform fee of total amount
              final platformFee = itemsTotal * 0.02;

              final discount = items.isEmpty
                  ? 0.0
                  : controller.calculateCouponDiscount(itemsTotal);

              final grandTotal = items.isEmpty
                  ? 0.0
                  : itemsTotal + platformFee - discount;

              return RefreshIndicator(
                onRefresh: () async {
                  await controller.loadCart();
                },
                child: Column(
                  children: [
                    // Expanded + SingleChildScrollView = the whole cart page
                    // scrolls as items grow, instead of overflowing.
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDeliveryAddress(context, controller),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: Text(
                                "Add Your Cart",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            items.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 40,
                                    ),
                                    child: Center(
                                      child: Image.asset(
                                        "assets/images/empty_cart.png",
                                        height: 75,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: items.length,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (_, index) {
                                      final item = items[index];

                                      return _buildCartItem(
                                        context,
                                        item: item,
                                      );
                                    },
                                  ),
                            const SizedBox(height: 8),
                            _buildCouponSection(context, itemsTotal),
                            const SizedBox(height: 8),
                            _buildOrderSummary(
                              itemsTotal: itemsTotal,
                              platformFee: platformFee,
                              discount: discount,
                              grandTotal: grandTotal,
                            ),
                            const SizedBox(height: 8),
                            _buildFeatureIcons(),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(
                      totalQuantity: totalQuantity,
                      grandTotal: grandTotal,
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: context.colorScheme.surface,
      elevation: 0.5,

      title: Text(
        'My Cart',
        style: context.textStyle.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildDeliveryAddress(
    BuildContext context,
    DashboardController controller,
  ) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LocationWrapper(
        realtime: false,
        child: (position, refresh) {
          return Obx(
            () => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.blue,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DELIVER TO',
                        style: context.textStyle.labelSmall?.copyWith(
                          color: Colors.grey,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        controller.userName.value.isEmpty
                            ? 'Guest User'
                            : controller.userName.value,
                        style: context.textStyle.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        controller.deliveryAddress.value.isEmpty
                            ? position.fullAddress
                            : controller.deliveryAddress.value,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      SizedBox(height: 4),

                      Text(
                        controller.deliveryMobile.value.isEmpty
                            ? (controller.mobileNumber.value ?? '')
                            : controller.deliveryMobile.value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                OutlinedButton(
                  onPressed: () {
                    showEditDeliveryAddressSheet(context, position);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: const Text("Edit"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, {required CartModel item}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: context.colorScheme.inversePrimary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ImageWidget(
                url: item.image,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: context.textStyle.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'OIT',
                  style: context.textStyle.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '₹${item.price.round()}',
                  style: context.textStyle.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _buildQuantityControl(item),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(CartModel item) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyButton(
            icon: Icons.remove,
            onTap: () => controller.decrementCartItem(item),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${item.quantity}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          _qtyButton(
            icon: Icons.add,
            onTap: () => controller.incrementCartItem(item),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: icon == Icons.remove
              ? const BorderRadius.horizontal(left: Radius.circular(7))
              : const BorderRadius.horizontal(right: Radius.circular(7)),
        ),
        child: Icon(icon, size: 16, color: Colors.blue),
      ),
    );
  }

  Widget _buildCouponSection(BuildContext context, double itemsTotal) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Obx(() {
        final applied = controller.appliedCoupon.value;
        final error = controller.couponError.value;

        if (applied != null) {
          return Row(
            children: [
              const Icon(
                Icons.discount_outlined,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "'${applied['code']}' applied",
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.removeCoupon,
                child: const Text(
                  'Remove',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.discount_outlined,
                  color: Colors.grey,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller.couponController,
                    decoration: const InputDecoration(
                      hintText: 'Enter coupon code',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    controller.applyCoupon(
                      controller.couponController.text,
                      itemsTotal,
                    );
                  },
                  child: const Text(
                    'Apply',
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),

            /// Suggestions — sirf tab dikhenge jab type kiya ho aur db me match mile
            if (controller.filteredCoupons.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 30, right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: controller.filteredCoupons.map((c) {
                    return InkWell(
                      onTap: () {
                        controller.couponController.text = c['code'];
                        controller.filteredCoupons.clear();
                        controller.applyCoupon(c['code'], itemsTotal);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade100),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              size: 14,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              c['code'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              c['discount_type'] == 'percent'
                                  ? '${c['discount_value']}% OFF'
                                  : '₹${c['discount_value']} OFF',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 30),
                child: Text(
                  error,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            _buildAvailableCouponsList(),
          ],
        );
      }),
    );
  }

  Widget _buildAvailableCouponsList() {
    return Obx(() {
      final coupons = controller.availableCoupons;

      /// Coupon list khali ho to kuch bhi nahi dikhega
      if (coupons.isEmpty) return const SizedBox.shrink();

      return Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available Coupons',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            ...coupons.map((c) {
              final code = c['code'] as String;
              final type = c['discount_type'] as String;
              final value = c['discount_value'];
              final minOrder = (c['min_order_amount'] as num?) ?? 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer_outlined,
                      size: 18,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            code,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type == 'percent'
                                ? '$value% OFF${minOrder > 0 ? ' on orders above ₹${minOrder.round()}' : ''}'
                                : '₹$value OFF${minOrder > 0 ? ' on orders above ₹${minOrder.round()}' : ''}',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        Get.snackbar(
                          "Copied",
                          "$code copied to clipboard",
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 1),
                        );
                      },
                      icon: const Icon(
                        Icons.copy,
                        size: 14,
                        color: Colors.blue,
                      ),
                      label: const Text(
                        'Copy',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      );
    });
  }

  Widget _buildOrderSummary({
    required double itemsTotal,
    required double platformFee,
    required double discount,
    required double grandTotal,
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _summaryRow('Items Total', '₹${itemsTotal.round()}'),
          const SizedBox(height: 8),
          _summaryRow('Platform Fee', '₹${platformFee.round()}'),
          if (discount > 0) ...[
            const SizedBox(height: 8),
            _summaryRow(
              '🏷  Discount',
              '-₹${discount.round()}',
              valueColor: Colors.green,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              Text(
                '₹${grandTotal.round()}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureIcons() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _featureIcon(Icons.access_time, '30-60 Mins'),
          _featureDivider(),
          _featureIcon(Icons.verified_outlined, 'Fresh Water\nGuaranteed'),
          _featureDivider(),
          _featureIcon(Icons.lock_outline, 'Secure\nPayment'),
        ],
      ),
    );
  }

  Widget _featureIcon(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 26),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black54,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _featureDivider() {
    return Container(height: 36, width: 1, color: Colors.grey.shade200);
  }

  Widget _buildBottomBar({
    required int totalQuantity,
    required double grandTotal,
  }) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total ($totalQuantity item${totalQuantity == 1 ? '' : 's'})',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
              Text(
                '₹${grandTotal.round()}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                _proceedToCheckout(grandTotal);
              },
              icon: const Text(
                'Proceed To Checkout',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              label: const Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 18,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showEditDeliveryAddressSheet(
    BuildContext context,
    GeoLocation location,
  ) {
    final user = CommonController.to.userData.value;

    final houseCtrl = TextEditingController(text: location.name ?? '');

    final areaCtrl = TextEditingController(text: location.fullAddress);

    final landmarkCtrl = TextEditingController(
      text: location.subLocality ?? '',
    );

    final mobileCtr = TextEditingController(text: user?.mobile ?? '');

    final cityCtrl = TextEditingController(
      text: location.locality ?? location.administrativeArea ?? '',
    );

    final pincodeCtrl = TextEditingController(text: location.postalCode ?? '');

    final selectedType = RxInt(0);
    final typeOptions = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.work_outline_rounded, label: 'Work'),
      (icon: Icons.location_on_outlined, label: 'Other'),
    ];

    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      Obx(
        () => SafeArea(
          child: Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(Get.context!).viewInsets.bottom + 20,
            ),
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Drag Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: context.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),

                  /// Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Edit Delivery Address',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: context.colorScheme.primary,
                                  ),
                            ),
                            Spacing.h4,
                            Text(
                              'Update your delivery details for faster and accurate delivery.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: context.colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: Get.back,
                        child: Icon(
                          Icons.close,
                          size: 20,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  Spacing.h16,

                  /// GPS Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: context.colorScheme.primary.withOpacity(.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: context.colorScheme.primary.withOpacity(.20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.colorScheme.primary.withOpacity(.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.gps_fixed_rounded,
                            size: 18,
                            color: context.colorScheme.primary,
                          ),
                        ),
                        Spacing.w12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Using current GPS location',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: context.colorScheme.onSurface,
                                    ),
                              ),
                              Spacing.h4,
                              Text(
                                location.shortAddress.isEmpty
                                    ? location.fullAddress
                                    : location.shortAddress,

                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color:
                                          context.colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Spacing.h12,

                  TextFieldWithLabel(
                    padding: const EdgeInsets.all(0),
                    label: 'Room / Flat / House No.',
                    controller: houseCtrl,
                    prefix: const Icon(Icons.home_outlined),
                  ),

                  Spacing.h12,

                  TextFieldWithLabel(
                    padding: const EdgeInsets.all(0),
                    label: 'Area / Street / Locality',
                    controller: areaCtrl,
                    prefix: const Icon(Icons.location_on_outlined),
                  ),

                  Spacing.h12,

                  TextFieldWithLabel(
                    padding: const EdgeInsets.all(0),
                    label: 'Nearby Landmark (Optional)',
                    controller: landmarkCtrl,
                    prefix: const Icon(Icons.navigation_outlined),
                  ),
                  Spacing.h12,
                  TextFieldWithLabel(
                    padding: const EdgeInsets.all(0),
                    label: 'Enter Phone Number',
                    controller: mobileCtr,
                    prefix: const Icon(Icons.phone_android),
                  ),

                  Spacing.h12,

                  Row(
                    children: [
                      Expanded(
                        child: TextFieldWithLabel(
                          padding: const EdgeInsets.all(0),
                          label: 'City',
                          controller: cityCtrl,
                          prefix: const Icon(Icons.location_city_outlined),
                        ),
                      ),
                      Spacing.w12,
                      Expanded(
                        child: TextFieldWithLabel(
                          padding: const EdgeInsets.all(0),
                          label: 'Pin Code',
                          controller: pincodeCtrl,
                          textInputType: TextInputType.number,
                          prefix: const Icon(Icons.pin_drop_outlined),
                        ),
                      ),
                    ],
                  ),

                  Spacing.h12,

                  /// Save address as
                  Text(
                    'Save address as',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  Spacing.h8,

                  Row(
                    children: List.generate(typeOptions.length, (i) {
                      final opt = typeOptions[i];
                      final isSelected = selectedType.value == i;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => selectedType.value = i,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsets.only(
                              right: i < typeOptions.length - 1 ? 10 : 0,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.colorScheme.primary
                                  : context.colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? context.colorScheme.primary
                                    : context.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  opt.icon,
                                  size: 16,
                                  color: isSelected
                                      ? context.colorScheme.onPrimary
                                      : context.colorScheme.onSurfaceVariant,
                                ),
                                Spacing.w8,
                                Text(
                                  opt.label,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: isSelected
                                            ? context.colorScheme.onPrimary
                                            : context.colorScheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  Spacing.h24,

                  RoundedButton(
                    width: double.infinity,
                    foregroundColor: context.colorScheme.onPrimary,
                    backgroundColor: context.colorScheme.primary,
                    text: 'Save Address',
                    onPressed: () {
                      controller.updateDeliveryAddress(
                        address:
                            '${houseCtrl.text}, ${areaCtrl.text}, ${landmarkCtrl.text}',
                        mobile: mobileCtr.text,
                        city: cityCtrl.text,
                      );

                      Get.back();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _proceedToCheckout(double grandTotal) {
    /// Ensure SavedAddressController is registered
    if (!Get.isRegistered<SavedAddressController>()) {
      Get.put(SavedAddressController());
    }
    Get.toNamed(
      AppRoutes.savedAddress,
      arguments: {'selectMode': true, 'grand_total': grandTotal},
    );
  }
}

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
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loction_wrapper.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../core/widgets/text_field_with_label.dart';
import '../../../data/models/geo_location.dart';
import '../../../route/app_routes.dart';
import '../saved_address/saved_address_controller.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
/// Refactored for full responsiveness and accessibility.

class AddCartScreen extends GetView<DashboardController> {
  const AddCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Obx(() {
          final state = controller.cartState.value;

          return state.when(
            none: () => const Center(child: Text("No cart data")),
            loading: () => const Center(child: Loader()),
            error: (error) =>
                const ErrorTextWidget(msg: "No Internet Connection"),
            success: (items) {
              if (items.isEmpty) {
                return Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/empty_cart.png",
                          height: context.isTabletDevice ? 300 : 220,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Your Cart is Empty",
                          style: context.textStyle.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            "Looks like you haven't added anything to your cart yet.",
                            textAlign: TextAlign.center,
                            style: context.textStyle.bodyMedium?.copyWith(
                              color: context.colorScheme.outline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        RoundedButton(
                          text: "Shop Now",
                          width: 200,
                          onPressed: () => Get.back(),
                        ),
                      ],
                    ),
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

              final platformFee = itemsTotal * 0.02;
              final discount = controller.calculateCouponDiscount(itemsTotal);
              final grandTotal = itemsTotal + platformFee - discount;

              return RefreshIndicator(
                onRefresh: () async => await controller.loadCart(),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 800),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDeliveryAddress(context),
                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    "Your Items (${items.length})",
                                    style: context.textStyle.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ListView.separated(
                                  itemCount: items.length,
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  itemBuilder: (_, index) {
                                    return _buildCartItem(
                                      context,
                                      item: items[index],
                                    );
                                  },
                                ),
                                const SizedBox(height: 24),
                                _buildCouponSection(context, itemsTotal),
                                const SizedBox(height: 24),
                                _buildOrderSummary(
                                  context,
                                  itemCount: items.length,
                                  itemsTotal: itemsTotal,
                                  platformFee: platformFee,
                                  discount: discount,
                                  grandTotal: grandTotal,
                                ),
                                const SizedBox(height: 24),
                                _buildFeatureIcons(context),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _buildBottomBar(
                      context,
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
      backgroundColor: context.colorScheme.surfaceContainerLowest,
      elevation: 0,
      title: Text(
        'My Cart',
        style: context.textStyle.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: context.colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () {
          if (controller.selectedIndex.value != 0) {
            controller.changeTab(0);
          } else {
            Get.back();
          }
        },
      ),
    );
  }

  Widget _buildDeliveryAddress(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(20),
      child: LocationWrapper(
        realtime: false,
        child: (position, refresh) {
          return Obx(
            () => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.colorScheme.primary.withOpacityX(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: context.colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DELIVER TO',
                        style: context.textStyle.labelSmall?.copyWith(
                          color: context.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.userName.value.isEmpty
                            ? 'Guest User'
                            : controller.userName.value,
                        style: context.textStyle.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.deliveryAddress.value.isEmpty
                            ? position.fullAddress
                            : controller.deliveryAddress.value,
                        style: context.textStyle.bodySmall?.copyWith(
                          color: context.colorScheme.outline,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (controller.deliveryMobile.value.isNotEmpty ||
                          controller.mobileNumber.value != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          controller.deliveryMobile.value.isEmpty
                              ? (controller.mobileNumber.value)
                              : controller.deliveryMobile.value,
                          style: context.textStyle.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () =>
                      showEditDeliveryAddressSheet(context, position),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    "Change",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, {required CartModel item}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ImageWidget(
              url: item.image,
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyle.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.price.round()}',
                  style: context.textStyle.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: context.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          _buildQuantityControl(context, item),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(BuildContext context, CartModel item) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyButton(
            icon: Icons.remove,
            onTap: () => controller.decrementCartItem(item),
            context: context,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '${item.quantity}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          _qtyButton(
            icon: Icons.add,
            onTap: () => controller.incrementCartItem(item),
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 16, color: context.colorScheme.primary),
      ),
    );
  }

  Widget _buildCouponSection(BuildContext context, double itemsTotal) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final applied = controller.appliedCoupon.value;
        final error = controller.couponError.value;

        if (applied != null) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: context.customColors.success.withOpacityX(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.customColors.success.withOpacityX(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: context.customColors.success,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "'${applied['code']}' Applied!",
                    style: TextStyle(
                      color: context.customColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.removeCoupon,
                  child: Text(
                    'Remove',
                    style: TextStyle(
                      color: context.colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    color: context.colorScheme.outline,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller.couponController,
                      decoration: const InputDecoration(
                        hintText: 'Apply Promo Code',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => controller.applyCoupon(
                      controller.couponController.text,
                      itemsTotal,
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 16),
                child: Text(
                  error,
                  style: TextStyle(
                    color: context.colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
            _buildAvailableCouponsList(context),
          ],
        );
      }),
    );
  }

  Widget _buildAvailableCouponsList(BuildContext context) {
    return Obx(() {
      final coupons = controller.availableCoupons;
      if (coupons.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Available Coupons',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...coupons.map((c) => _buildCouponCard(context, c)),
        ],
      );
    });
  }

  Widget _buildCouponCard(BuildContext context, Map<String, dynamic> c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.colorScheme.primary.withOpacityX(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.discount_rounded,
            color: context.colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c['code'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  c['discount_type'] == 'percent'
                      ? '${c['discount_value']}% OFF on orders above ₹${c['min_order_amount']}'
                      : '₹${c['discount_value']} OFF on orders above ₹${c['min_order_amount']}',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: c['code']));
              Get.snackbar(
                "Copied",
                "Code copied",
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text(
              'Copy',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(
    BuildContext context, {
    required int itemCount,
    required double itemsTotal,
    required double platformFee,
    required double discount,
    required double grandTotal,
  }) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: context.textStyle.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow(
            'Price ($itemCount items)',
            '₹${itemsTotal.round()}',
            context: context,
          ),
          const SizedBox(height: 12),
          _summaryRow(
            'Platform Fee',
            '₹${platformFee.round()}',
            context: context,
          ),
          if (discount > 0) ...[
            const SizedBox(height: 12),
            _summaryRow(
              'Coupon Discount',
              '-₹${discount.round()}',
              valueColor: context.customColors.success,
              context: context,
            ),
          ],
          const Divider(height: 32),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Amount',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '₹${grandTotal.round()}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: context.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    Color? valueColor,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: context.colorScheme.outline,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: valueColor),
        ),
      ],
    );
  }

  Widget _buildFeatureIcons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _featureIcon(Icons.local_shipping_rounded, 'Express Delivery', context),
        _featureIcon(Icons.verified_user_rounded, 'Safe & Hygienic', context),
        _featureIcon(Icons.lock_person_rounded, 'Secure Payments', context),
      ],
    );
  }

  Widget _featureIcon(IconData icon, String label, BuildContext context) {
    return Flexible(
      child: Column(
        children: [
          Icon(icon, color: context.colorScheme.outline, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: context.colorScheme.outline),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context, {
    required int totalQuantity,
    required double grandTotal,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '₹${grandTotal.round()}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'View Price Details',
                style: TextStyle(
                  fontSize: 12,
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200),
            child: RoundedButton(
              text: 'Proceed to Payment',
              onPressed: () => _proceedToCheckout(grandTotal),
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

    final selectedType = 0.obs;
    final typeOptions = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.work_outline_rounded, label: 'Work'),
      (icon: Icons.location_on_outlined, label: 'Other'),
    ];

    Get.bottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      Padding(
        padding: EdgeInsets.only(top: context.screenHeight * 0.1),
        child: Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delivery Address',
                        style: context.textStyle.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFieldWithLabel(
                        label: 'House No. / Building',
                        controller: houseCtrl,
                      ),
                      const SizedBox(height: 16),
                      TextFieldWithLabel(
                        label: 'Street / Area',
                        controller: areaCtrl,
                      ),
                      const SizedBox(height: 16),
                      TextFieldWithLabel(
                        label: 'Landmark',
                        controller: landmarkCtrl,
                      ),
                      const SizedBox(height: 16),
                      TextFieldWithLabel(
                        label: 'Mobile Number',
                        controller: mobileCtr,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFieldWithLabel(
                              label: 'City',
                              controller: cityCtrl,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFieldWithLabel(
                              label: 'Pin Code',
                              controller: pincodeCtrl,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Save as',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(typeOptions.length, (i) {
                          return Expanded(
                            child: Obx(() {
                              final isSelected = selectedType.value == i;
                              return GestureDetector(
                                onTap: () => selectedType.value = i,
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: i < 2 ? 12 : 0,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? context.colorScheme.primary
                                        : context
                                              .colorScheme
                                              .surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : context.colorScheme.outlineVariant
                                                .withOpacityX(0.5),
                                    ),
                                  ),
                                  child: Icon(
                                    typeOptions[i].icon,
                                    color: isSelected
                                        ? context.colorScheme.onPrimary
                                        : context.colorScheme.outline,
                                  ),
                                ),
                              );
                            }),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),
                      RoundedButton(
                        text: 'Save & Continue',
                        width: double.infinity,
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
            ],
          ),
        ),
      ),
    );
  }

  void _proceedToCheckout(double grandTotal) {
    Get.toNamed(AppRoutes.orderSummary);
  }
}

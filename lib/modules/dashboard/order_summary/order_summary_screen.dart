import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/ad_mob_service.dart';
import 'order_summary_controller.dart';
import '../data/model/add_cart_model.dart';
import '../../../route/app_routes.dart';

class OrderSummaryScreen extends GetView<OrderSummaryController> {
  const OrderSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Order Summary', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.cartItems.isEmpty) {
            return _buildEmptyState(context);
          }
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildAddressSection(context),
                      const Divider(height: 1, thickness: 8),
                      _buildDeliveryTimeSection(context),
                      const Divider(height: 1, thickness: 8),
                      _buildDeliveryNoteSection(context),
                      const Divider(height: 1, thickness: 8),
                      _buildItemsSection(context),
                      const Divider(height: 1, thickness: 8),
                      _buildPaymentSection(context),
                      const Divider(height: 1, thickness: 8),
                      _buildPriceDetails(context),
                      _buildCancellationPolicy(context),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(context),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: context.colorScheme.outlineVariant),
          const SizedBox(height: 16),
          const Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          RoundedButton(
            text: 'Go Back',
            width: 150,
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSection(BuildContext context) {
    return Obx(() {
      final address = controller.selectedAddress.value;
      return Container(
        color: context.colorScheme.surfaceContainerLowest,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, color: context.colorScheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Delivery Address',
                      style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => Get.toNamed(AppRoutes.savedAddress, arguments: {'selectMode': true}),
                  child: const Text('Change', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (address != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${address.type} - ${address.mobile}',
                      style: context.textStyle.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.fullAddress,
                      style: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text('No address selected', style: TextStyle(color: context.colorScheme.error, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: controller.isLocationLoading.value ? null : controller.useCurrentLocation,
                icon: controller.isLocationLoading.value
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location_rounded, size: 18),
                label: const Text('Use Current Location'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildDeliveryTimeSection(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: context.customColors.info.withOpacityX(0.1), shape: BoxShape.circle),
            child: Icon(Icons.timer_outlined, color: context.customColors.info, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Expected Delivery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text('By 6:30 PM Today', style: TextStyle(color: context.colorScheme.outline, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: context.customColors.info.withOpacityX(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text('EXPRESS', style: TextStyle(color: context.customColors.info, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryNoteSection(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Instructions',
            style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.deliveryNoteController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'e.g. Call before delivery, Leave at gate...',
              hintStyle: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline),
              filled: true,
              fillColor: context.colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            style: context.textStyle.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Items (${controller.cartItems.length})',
                style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Add More'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Obx(() => ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.cartItems.length,
                separatorBuilder: (_, __) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final item = controller.cartItems[index];
                  return _buildCartItem(context, item);
                },
              )),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartModel item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ImageWidget(url: item.image, width: 70, height: 70, fit: BoxFit.cover),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => controller.removeItem(item),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration:  BoxDecoration(
                    color: context.colorScheme.surface, 
                    shape: BoxShape.circle, 
                    boxShadow: [BoxShadow(blurRadius: 4, color: context.colorScheme.shadow.withOpacityX(0.2))],
                  ),
                  child: Icon(Icons.close, size: 14, color: context.colorScheme.error),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: context.textStyle.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '₹${item.price.round()} per unit',
                style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
              ),
              const SizedBox(height: 8),
              _buildQuantityControl(context, item),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FittedBox(
              child: Text(
                '₹${(item.price * item.quantity).round()}',
                style: context.textStyle.bodyLarge?.copyWith(fontWeight: FontWeight.w900, color: context.colorScheme.primary),
              ),
            ),
            if (item.oldPrice > item.price)
              FittedBox(
                child: Text(
                  '₹${(item.oldPrice * item.quantity).round()}',
                  style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline, decoration: TextDecoration.lineThrough),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuantityControl(BuildContext context, CartModel item) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyIconBtn(Icons.remove, () => controller.decrementItem(item)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
          _qtyIconBtn(Icons.add, () => controller.incrementItem(item)),
        ],
      ),
    );
  }

  Widget _qtyIconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: Get.context!.colorScheme.primary),
      ),
    );
  }

  Widget _buildPaymentSection(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Method',
            style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...controller.paymentMethods.map((method) => Obx(() {
                final isSelected = controller.selectedPaymentMethod.value == method['id'];
                return InkWell(
                  onTap: () => controller.selectPaymentMethod(method['id']),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? context.colorScheme.primary : context.colorScheme.outlineVariant.withOpacityX(0.5),
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: isSelected ? context.colorScheme.primary.withOpacityX(0.05) : null,
                    ),
                    child: Row(
                      children: [
                        Icon(method['icon'], color: isSelected ? context.colorScheme.primary : context.colorScheme.outline),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method['title'],
                                style: context.textStyle.bodyMedium?.copyWith(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              Text(
                                method['subtitle'],
                                style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
                              ),
                            ],
                          ),
                        ),
                        Radio<String>(
                          value: method['id'],
                          groupValue: controller.selectedPaymentMethod.value,
                          onChanged: (val) => controller.selectPaymentMethod(val!),
                          activeColor: context.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                );
              })),
        ],
      ),
    );
  }

  Widget _buildPriceDetails(BuildContext context) {
    return Container(
      color: context.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Details',
            style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _priceRow(context, 'Price (${controller.cartItems.length} items)', '₹${controller.itemsTotal.round()}'),
          const SizedBox(height: 12),
          _priceRow(context, 'Platform Fee', '₹${controller.platformFee.round()}'),
          if (controller.discount > 0) ...[
            const SizedBox(height: 12),
            _priceRow(context, 'Discount', '-₹${controller.discount.round()}', valueColor: context.customColors.success),
          ],
          const Divider(height: 32),
          _priceRow(
            context,
            'Total Amount',
            '₹${controller.grandTotal.round()}',
            isTotal: true,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: context.customColors.success.withOpacityX(0.1), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: context.customColors.success),
                const SizedBox(width: 8),
                Text('You saved ₹${(controller.discount + (controller.cartItems.fold(0.0, (sum, item) => sum + (item.oldPrice > 0 ? (item.oldPrice - item.price) * item.quantity : 0)))).round()} on this order',
                    style: TextStyle(color: context.customColors.success, fontSize: 11, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(BuildContext context, String label, String value, {Color? valueColor, bool isTotal = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: isTotal ? context.textStyle.titleMedium?.copyWith(fontWeight: FontWeight.bold) : context.textStyle.bodyMedium,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: isTotal
              ? context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: context.colorScheme.primary)
              : context.textStyle.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: valueColor),
        ),
      ],
    );
  }

  Widget _buildCancellationPolicy(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cancellation Policy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            'Orders cannot be cancelled once they are out for delivery. A cancellation fee may apply if cancelled after 10 minutes of placement.',
            style: TextStyle(color: context.colorScheme.outline, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        boxShadow: [BoxShadow(color: context.colorScheme.shadow.withOpacityX(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '₹${controller.grandTotal.round()}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                Text(
                  'View price details',
                  style: TextStyle(fontSize: 12, color: context.colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          RoundedButton(
            text: 'Place Order',
            width: 160,
            onPressed: () {
              // Show ad before placing order
              AdMobService.showInterstitialAd(
                onAdDismissed: (ad) => controller.placeOrder(),
              );
            },
          ),
        ],
      ),
    );
  }
}

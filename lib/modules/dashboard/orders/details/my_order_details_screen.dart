import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/extensions.dart';
import '../data/models/order_model.dart';
import 'orders_controller.dart';

class MyOrderDetailsScreen extends GetView<OrdersController> {
  const MyOrderDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
        centerTitle: true,
        leading: BackButton(color: context.colorScheme.onSurface),
        title: Text(
          "My Orders",
          style: TextStyle(
            color: context.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: context.colorScheme.outlineVariant),
                  const SizedBox(height: 16),
                  Text(
                    "No orders yet",
                    style: context.textStyle.titleMedium?.copyWith(color: context.colorScheme.outline),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.fetchOrders,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: controller.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final order = controller.orders[index];
                return _buildOrderCard(context, order);
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    Color statusColor;
    Color statusBg;
    switch (order.orderStatus.toLowerCase()) {
      case 'delivered':
        statusColor = context.customColors.success;
        statusBg = context.customColors.success.withOpacityX(0.1);
        break;
      case 'cancelled':
        statusColor = context.colorScheme.error;
        statusBg = context.colorScheme.error.withOpacityX(0.1);
        break;
      case 'out_for_delivery':
        statusColor = context.customColors.info;
        statusBg = context.customColors.info.withOpacityX(0.1);
        break;
      default:
        statusColor = context.colorScheme.primary;
        statusBg = context.colorScheme.primary.withOpacityX(0.1);
    }

    final dateStr = DateFormat('dd MMM, yyyy').format(order.createdAt);
    final isActionable = order.orderStatus == 'pending' || order.orderStatus == 'out_for_delivery';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header Row: Order ID & Status Tag
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Order ID: #${order.id.substring(0, 8).toUpperCase()}",
                      style: context.textStyle.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  order.orderStatus.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, thickness: 1, color: Color(0xffF1F3F6)),
          ),

          /// Product Details Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.colorScheme.primary.withOpacityX(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  order.isSubscription ? Icons.repeat_rounded : Icons.inventory_2_outlined,
                  color: context.colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.waterName,
                      style: context.textStyle.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Qty: ${order.quantity} ${order.quantity > 1 ? 'Cans' : 'Can'}${order.isSubscription ? ' (${order.subscriptionFrequency})' : ''}",
                      style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "₹${order.grandTotal.round()}",
                style: context.textStyle.titleMedium?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          /// Dynamic Action Buttons Footer
          if (isActionable) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: context.colorScheme.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      "Cancel Order",
                      style: TextStyle(color: context.colorScheme.primary, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colorScheme.primary,
                      foregroundColor: context.colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      "Track Delivery",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            )
          ] else ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.refresh, size: 16, color: context.colorScheme.outline),
                label: Text(
                  "Buy Again / Reorder",
                  style: TextStyle(color: context.colorScheme.outline, fontSize: 13),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: context.colorScheme.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            )
          ],
        ],
      ),
    );
  }
}

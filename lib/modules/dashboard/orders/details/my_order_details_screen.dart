/// @Created by Adarsh Tiwari on 6/18/2026
/// @Created by Adarsh Tiwari on 6/18/2026
import 'package:flutter/material.dart';

import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/extensions.dart';

class MyOrderDetailsScreen extends StatelessWidget {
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// 1. Active/Current Order
            _buildOrderCard(
              orderId: "WK-98432",
              date: "18 June, 2026",
              status: "Out for Delivery",
              statusColor: context.colorScheme.primary,
              statusBg: context.colorScheme.primary.withOpacityX(0.1),
              productName: "20L Drinking Water Can",
              quantity: 2,
              totalPrice: "₹160",
              isActionable: true,
              context: context,
            ),
        
            const SizedBox(height: 14),
        
            /// 2. Past Order (Delivered)
            _buildOrderCard(
              orderId: "WK-97120",
              date: "15 June, 2026",
              status: "Delivered",
              statusColor: context.customColors.success,
              statusBg: context.customColors.success.withOpacityX(0.1),
              productName: "20L Drinking Water Can",
              quantity: 2,
              totalPrice: "₹160",
              isActionable: false,
              context: context,
            ),
        
            const SizedBox(height: 14),
        
            /// 3. Past Order 2 (Delivered)
            _buildOrderCard(
              orderId: "WK-95681",
              date: "11 June, 2026",
              status: "Delivered",
              statusColor: context.customColors.success,
              statusBg: context.customColors.success.withOpacityX(0.1),
              productName: "20L Drinking Water Can",
              quantity: 1,
              totalPrice: "₹80",
              isActionable: false,
              context: context,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard({
    required String orderId,
    required String date,
    required String status,
    required Color statusColor,
    required Color statusBg,
    required String productName,
    required int quantity,
    required String totalPrice,
    required bool isActionable,
    required BuildContext context,
  }) {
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
                      "Order ID: #$orderId",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: TextStyle(color: context.colorScheme.outline, fontSize: 12),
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
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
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
                  Icons.inventory_2_outlined,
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
                      productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Qty: $quantity ${quantity > 1 ? 'Cans' : 'Can'}",
                      style: TextStyle(color: context.colorScheme.outline, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                totalPrice,
                style: TextStyle(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          /// Dynamic Action Buttons Footer
          if (isActionable) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 140),
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: context.colorScheme.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                    child: Text(
                      "Cancel Order",
                      style: TextStyle(color: context.colorScheme.primary, fontSize: 13),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 140),
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colorScheme.primary,
                      foregroundColor: context.colorScheme.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
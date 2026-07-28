import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/widgets/loader.dart';
import 'package:water_kart/modules/dashboard/data/model/product_list_model.dart';
import 'package:water_kart/modules/dashboard/water_details/water_details_controller.dart';

import '../../../core/network/ui_state.dart';
import '../../../core/widgets/image_widget.dart';
import '../data/model/add_cart_model.dart';

/// @Created by Adarsh Tiwari on 6/18/2026
class WaterDetailsScreen extends GetView<WaterDetailsController> {
  const WaterDetailsScreen({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),

      body: Obx(() {
        return controller.supplierState.value.when(
          loading: () => const Center(child: Loader()),

          error: (error) => Center(child: Text(error)),

          success: (supplier) {
            return Scaffold(
              bottomNavigationBar: _buildBottomBar(context,supplier),
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildImageSection(supplier),
                      _buildDetailsSection(supplier),
                    ],
                  ),
                ),
              ),
            );
          },

          none: () => const SizedBox(),
        );
      }),
    );
  }

  // ─── Image / Hero Section ──────────────────────────────────────────────────
  Widget _buildImageSection(SupplierModel supplier) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 240,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1A4A6B), Color(0xFF2A7BB5)],
                ),
              ),
              child: Center(
                child: ImageWidget(url: supplier.imageUrl, fit: BoxFit.cover),
              ),
            ),
          ),
          // Top nav
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleIconBtn(Icons.arrow_back_ios_new_rounded, onTap: () {
                  Get.back();
                }),
                Row(
                  children: [
                    _circleIconBtn(Icons.share_outlined),
                    const SizedBox(width: 8),
                    _circleIconBtn(Icons.favorite_border_rounded),
                  ],
                ),
              ],
            ),
          ),
          // Badges
          Positioned(
            top: 54,
            left: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _badge(
                  '⭐  Top Rated',
                  bg: const Color(0xFFFFF3CD),
                  text: const Color(0xFF856404),
                ),
                const SizedBox(height: 6),
                _badge(
                  '🚚  Fast Delivery',
                  bg: const Color(0xFF1B7A6B),
                  text: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconBtn(IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6),
          ],
        ),
        child: Icon(icon, size: 18, color: Colors.black87),
      ),
    );
  }

  Widget _badge(String label, {required Color bg, required Color text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ─── Details Section ────────────────────────────────────────────────────────

  Widget _buildDetailsSection(SupplierModel supplier) {
    final discount = controller.calculateDiscount(
      supplier.price,
      supplier.oldPrice,
    );

    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            supplier.title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0D1B2A),
              height: 1.25,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            supplier.subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF6B7280),
            ),
          ),

          const SizedBox(height: 12),

          // Meta Row
          Row(
            children: [
              _metaChip(
                Icons.star_rounded,
                supplier.rating.toString(),
                iconColor: Colors.amber,
              ),
              const SizedBox(width: 10),
              _metaChip(
                Icons.location_on_outlined,
                supplier.distance,
              ),
              const SizedBox(width: 10),
              _metaChip(
                Icons.access_time_rounded,
                supplier.deliveryTime,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Price Card
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '₹${supplier.price}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0D1B2A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹${supplier.oldPrice}',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade400,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    if (discount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$discount% OFF',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF166534),
                          ),
                        ),
                      ),
                  ],
                ),

                const Spacer(),
                _quantitySelector(),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Features
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _featureIcon(
                Icons.water_drop_outlined,
                'RO\nPurified',
              ),
              _featureIcon(
                Icons.ac_unit_rounded,
                'Cold\nStorage',
              ),
              _featureIcon(
                Icons.science_outlined,
                'Lab\nTested',
              ),
              _featureIcon(
                Icons.local_shipping_outlined,
                'Same\nDay',
              ),
            ],
          ),

          const SizedBox(height: 24),

          // About
          const Text(
            'About This Water',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0D1B2A),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            supplier.description,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4B5563),
              height: 1.6,
            ),
          ),

          const SizedBox(height: 20),

          // Delivery Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_shipping_outlined,
                        color: Color(0xFF2563EB),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Delivery Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 15,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),
                    Text(supplier.deliveryTime),

                    const SizedBox(width: 16),

                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 15,
                      color: Color(0xFF6B7280),
                    ),
                    const SizedBox(width: 4),

                    const Text('Min 1 Can'),
                  ],
                ),

                const Divider(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Availability'),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: supplier.stock
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        supplier.stock
                            ? 'In Stock'
                            : 'Out of Stock',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: supplier.stock
                              ? const Color(0xFF16A34A)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Supplier Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(
                    supplier.imageUrl,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        supplier.address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),

                if (supplier.isBestSeller)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Best Seller',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF57F17),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 60),
        ],
      ),
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Widget _metaChip(
    IconData icon,
    String label, {
    Color iconColor = const Color(0xFF6B7280),
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: iconColor),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
        ),
      ],
    );
  }

  Widget _quantitySelector() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Obx(
            () => Row(
          children: [
            _qtyBtn(
              Icons.remove,
              controller.decrementQty,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                '${controller.quantity.value}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            _qtyBtn(
              Icons.add,
              controller.incrementQty,
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          icon,
          size: 18,
          color: const Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _featureIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, size: 28, color: const Color(0xFF2563EB)),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ─── Bottom Bar ─────────────────────────────────────────────────────────────

  Widget _buildBottomBar(BuildContext context,SupplierModel supplier) {
    return SafeArea(
      child: Obx(() {
        final qty = controller.quantity.value;

        final double price = supplier.price;
        final total = price * qty;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '₹${total.toInt()}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('$qty Can'),
                ],
              ),

              const SizedBox(width: 16),

              Obx(() {
                final isAdded =
                controller.addedProductIds.contains(supplier.id.toString());
                return Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isAdded
                        ? null
                        : () {
                      controller.addToCart(
                        CartModel(
                          productId: supplier.id.toString(),
                          name: supplier.title,
                          price: supplier.price,
                          oldPrice: supplier.oldPrice,
                          quantity: controller.quantity.value,
                          image: supplier.imageUrl,
                        ),
                      );
                    },
                    icon: Icon(
                      isAdded ? Icons.check : Icons.shopping_cart_outlined,
                      size: 18,
                    ),
                    label: Text(
                      isAdded ? 'Added' : 'Add to Cart',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      isAdded ? Colors.green : context.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                );
              })
            ],
          ),
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/network/ui_state.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loader.dart';
import '../../../route/app_routes.dart';
import '../data/model/add_cart_model.dart';
import '../data/model/product_list_model.dart';
import 'water_details_controller.dart';

/// @Created by Adarsh Tiwari on 6/18/2026
/// Refactored for extreme responsiveness and immersive premium UI.

class WaterDetailsScreen extends GetView<WaterDetailsController> {
  const WaterDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return controller.supplierState.value.when(
        loading: () => const Scaffold(body: Center(child: Loader())),
        error: (error) => Scaffold(body: Center(child: Text(error))),
        success: (supplier) {
          return OrientationBuilder(
            builder: (context, orientation) {
              final isLandscape = orientation == Orientation.landscape;
              if (context.isTabletDevice || isLandscape) {
                return _buildImmersiveLandscape(context, supplier);
              }
              return _buildMobilePortrait(context, supplier);
            },
          );
        },
        none: () => const Scaffold(body: SizedBox()),
      );
    });
  }

  // ─── Immersive Landscape (Bulletproof & Premium) ──────────────────────────

  Widget _buildImmersiveLandscape(
    BuildContext context,
    SupplierModel supplier,
  ) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: Stack(
        children: [
          // 1. Immersive Background Image
          Positioned.fill(
            child: Hero(
              tag: supplier.id.toString(),
              child: ImageWidget(url: supplier.imageUrl, fit: BoxFit.cover),
            ),
          ),

          // 2. Premium Multi-layer Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacityX(0.9),
                    Colors.black.withOpacityX(0.5),
                    context.colorScheme.surface.withOpacityX(0.98),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0.0, 0.4, 0.8],
                ),
              ),
            ),
          ),

          // 3. Main Content Grid
          SafeArea(
            child: Row(
              children: [
                // Left Side: Hero Info
                Expanded(
                  flex: 11,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 32,
                    ),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopActions(context),
                        const SizedBox(height: 40),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            supplier.title,
                            style: context.textStyle.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: context.colorScheme.onSurface,
                              fontSize: 54,
                              letterSpacing: -2,
                              height: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Premium Hydration • ${supplier.distance} away',
                          style: context.textStyle.titleMedium?.copyWith(
                            color: context.colorScheme.onSurface.withOpacityX(0.6),
                          ),
                        ),

                        const SizedBox(height: 48),
                        _buildUrgencyIndicator(context),

                        const SizedBox(height: 40),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            _badge(
                              'FSSAI LICENSED',
                              bg: context.colorScheme.onSurface.withOpacityX(0.1),
                              text: context.colorScheme.onSurface,
                            ),
                            _badge(
                              '9-STAGE PURITY',
                              bg: context.customColors.info.withOpacityX(0.2),
                              text: context.customColors.info,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Right Side: Details Card
                Expanded(
                  flex: 10,
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(0, 16, 24, 16),
                    decoration: BoxDecoration(
                      color: context.colorScheme.surface,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacityX(0.3),
                          blurRadius: 50,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(36),
                            ),
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(32),
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                children: [
                                  _buildDetailsContent(context, supplier),
                                  const SizedBox(height: 32),
                                  _buildTrustPromise(context),
                                  const SizedBox(height: 32),
                                  _buildCustomerReviews(context),
                                  const SizedBox(height: 32),
                                  _buildFAQ(context),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _buildBottomBar(context, supplier),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Mobile Portrait Layout ──────────────────────────────────────────────

  Widget _buildMobilePortrait(BuildContext context, SupplierModel supplier) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      bottomNavigationBar: _buildBottomBar(context, supplier),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildImageSection(context, supplier)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildDetailsContent(context, supplier),
                  const SizedBox(height: 32),
                  _buildTrustPromise(context),
                  const SizedBox(height: 40),
                  _buildCustomerReviews(context),
                  const SizedBox(height: 32),
                  _buildFAQ(context),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Unique UI Components ────────────────────────────────────────────────

  Widget _buildUrgencyIndicator(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacityX(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacityX(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, color: Colors.amber.shade400, size: 22),
              const SizedBox(width: 8),
              const Text(
                'HIGH DEMAND',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: context.textStyle.bodyMedium?.copyWith(
                color: Colors.white,
              ),
              children: [
                const TextSpan(text: 'Only '),
                TextSpan(
                  text: '7 jars',
                  style: TextStyle(
                    color: Colors.amber.shade400,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const TextSpan(text: ' left near you!'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0.35,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacityX(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber.shade400),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustPromise(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.customColors.info.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.customColors.info.withOpacityX(0.1)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: context.colorScheme.primary,
            size: 44,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Safe Drink Promise',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'Every jar is sanitized and quality checked before dispatch.',
                  style: TextStyle(
                    color: context.colorScheme.outline,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQ(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick FAQs',
          style: context.textStyle.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _faqItem(
          context,
          'How fast is delivery?',
          'Under 45 mins for express locations.',
        ),
        _faqItem(
          context,
          'Are the cans sanitized?',
          'Yes, every can goes through a 5-step sanitization process.',
        ),
        _faqItem(
          context,
          'Can I schedule orders?',
          'Absolutely! Use the subscription tab for recurring orders.',
        ),
      ],
    );
  }

  Widget _faqItem(BuildContext context, String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            q,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            a,
            style: TextStyle(color: context.colorScheme.outline, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTopActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _circleIconBtn(
          Icons.arrow_back_ios_new_rounded,
          context,
          onTap: () => Get.back(),
        ),
        Row(
          children: [
            _circleIconBtn(
              Icons.share_outlined,
              context,
              onTap: () {
                Get.snackbar(
                  'Share',
                  'Sharing product details...',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
            const SizedBox(width: 12),
            _circleIconBtn(
              Icons.favorite_border_rounded,
              context,
              onTap: () {
                Get.snackbar(
                  'Favorite',
                  'Added to your favorites!',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
            ),
          ],
        ),
      ],
    );
  }
  Widget _buildCustomerReviews(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Customer Photos
            Expanded(
              child: Text(
                'Customer Photos',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyle.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(width: 8),

            // View All
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'View All',
                  maxLines: 1,
                  style: context.textStyle.labelLarge?.copyWith(
                    color: context.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 100,
                height: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/water.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return Container(
                        color: context.colorScheme.surfaceContainerHighest,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: context.colorScheme.outline,
                          size: 28,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Core Content Builder ───────────────────────────────────────────────

  Widget _buildDetailsContent(BuildContext context, SupplierModel supplier) {
    final discount = controller.calculateDiscount(
      supplier.price,
      supplier.oldPrice,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    supplier.title,
                    style: context.textStyle.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    supplier.subtitle,
                    style: context.textStyle.bodyMedium?.copyWith(
                      color: context.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            if (supplier.isBestSeller)
              _badge(
                'BEST SELLER',
                bg: const Color(0xFFFFF3CD),
                text: const Color(0xFF856404),
              ),
          ],
        ),

        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            _metaChip(
              Icons.star_rounded,
              '${supplier.rating} (1k+)',
              context,
              iconColor: context.customColors.warning,
            ),
            _metaChip(Icons.timer_outlined, '45 min', context),
            _metaChip(Icons.shield_outlined, 'Verified', context),
          ],
        ),

        const SizedBox(height: 32),

        // Price & Quantity
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '₹${supplier.price.toInt()}',
                  style: context.textStyle.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: context.colorScheme.primary,
                  ),
                ),
                if (supplier.oldPrice > supplier.price)
                  Text(
                    '₹${supplier.oldPrice.toInt()}',
                    style: context.textStyle.titleSmall?.copyWith(
                      color: context.colorScheme.outline,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
            _quantitySelector(context),
          ],
        ),

        const SizedBox(height: 32),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 3,
          children: [
            _featureIcon(Icons.water_drop_outlined, context, 'RO Purified'),
            _featureIcon(Icons.ac_unit_rounded, context, 'Cold Water'),
            _featureIcon(Icons.shield_moon_outlined, context, 'Seal Pack'),
            _featureIcon(Icons.local_shipping_outlined, context, 'Express'),
          ],
        ),

        const SizedBox(height: 40),
        Text(
          'About Product',
          style: context.textStyle.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          supplier.description,
          style: context.textStyle.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
            height: 1.6,
          ),
        ),

        const SizedBox(height: 40),
        _buildSupplierCard(context, supplier),
        const SizedBox(height: 24),
        _buildPurityDetails(context),
      ],
    );
  }

  Widget _buildPurityDetails(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withOpacityX(0.5),
        ),
      ),
      child: Column(
        children: [
          _purityRow(context, 'TDS Level', '80 - 120 ppm'),
          const Divider(height: 24),
          _purityRow(context, 'pH Balance', '7.2 (Neutral)'),
          const Divider(height: 24),
          _purityRow(context, 'Minerals', 'Zinc & Magnesium'),
        ],
      ),
    );
  }

  Widget _purityRow(
      BuildContext context,
      String label,
      String value,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: context.customColors.success,
          size: 18,
        ),

        const SizedBox(width: 10),

        Expanded(
          flex: 5,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            style: context.textStyle.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          flex: 4,
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            textAlign: TextAlign.end,
            style: context.textStyle.bodyMedium?.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Atoms & UI Elements ──────────────────────────────────────────────────

  Widget _circleIconBtn(
    IconData icon,
    BuildContext context, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white.withOpacityX(0.18),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }

  Widget _badge(String label, {required Color bg, required Color text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: text,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _metaChip(
    IconData icon,
    String label,
    BuildContext context, {
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withOpacityX(0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor ?? context.colorScheme.outline),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _quantitySelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Obx(
        () => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _qtyBtn(Icons.remove, () => controller.decrementQty()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${controller.quantity.value}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            _qtyBtn(Icons.add, () => controller.incrementQty()),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Get.context!.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Get.context!.colorScheme.shadow.withOpacityX(0.06), blurRadius: 4),
          ],
        ),
        child: Icon(icon, size: 18, color: Get.context!.colorScheme.primary),
      ),
    );
  }

  Widget _featureIcon(IconData icon, BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withOpacityX(0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.colorScheme.primary),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(BuildContext context, SupplierModel supplier) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.colorScheme.outlineVariant.withOpacityX(0.5),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ImageWidget(
              url: supplier.imageUrl,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supplier.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  supplier.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 12,
            color: context.colorScheme.outline,
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, SupplierModel supplier) {
    return SizedBox(
      height: context.screenHeight * 0.4,
      child: Stack(
        children: [
          Positioned.fill(
            child: Hero(
              tag: supplier.id.toString(),
              child: ImageWidget(url: supplier.imageUrl, fit: BoxFit.cover),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacityX(0.5), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildTopActions(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, SupplierModel supplier) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacityX(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
          child: Obx(() {
            final total = supplier.price * controller.quantity.value;
            final isAdded = controller.addedProductIds.contains(
              supplier.id.toString(),
            );

            return Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'TOTAL PRICE',
                      style: context.textStyle.labelSmall?.copyWith(
                        color: context.colorScheme.outline,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      child: Text(
                        '₹${total.toInt()}',
                        style: context.textStyle.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (!isAdded) {
                                await controller.addToCart(
                                  CartModel(
                                    productId: supplier.id.toString(),
                                    name: supplier.title,
                                    price: supplier.price,
                                    oldPrice: supplier.oldPrice,
                                    quantity: controller.quantity.value,
                                    image: supplier.imageUrl,
                                  ),
                                );
                              }
                              Get.toNamed(AppRoutes.orderSummary);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.colorScheme.secondary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const FittedBox(
                              child: Text(
                                'BUY NOW',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: isAdded
                                ? null
                                : () => controller.addToCart(
                                    CartModel(
                                      productId: supplier.id.toString(),
                                      name: supplier.title,
                                      price: supplier.price,
                                      oldPrice: supplier.oldPrice,
                                      quantity: controller.quantity.value,
                                      image: supplier.imageUrl,
                                    ),
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isAdded
                                  ? context.customColors.success
                                  : context.colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: FittedBox(
                              child: Text(
                                isAdded ? 'ADDED' : 'ADD CART',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

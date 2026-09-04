import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/utils/spacing.dart';
import 'package:water_kart/core/widgets/error_text_widget.dart';
import 'package:water_kart/core/widgets/loader.dart';
import 'package:water_kart/core/widgets/search_text_field.dart';
import 'package:water_kart/route/app_routes.dart';
import '../../../core/network/ui_state.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/ad_mob_native.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loction_wrapper.dart';
import '../dashboard_controller.dart';
import '../data/model/product_list_model.dart';

/// @Created by Adarsh Tiwari on 6/17/2026

// ══════════════════════════════════════════════════════
//  SEARCH SCREEN
// ══════════════════════════════════════════════════════
class SearchScreen extends GetView<DashboardController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              topBar(context),

              Padding(
                padding: const EdgeInsets.all(12),
                child: SearchTextField(
                  controller: controller.searchController,
                  hint: "Search water suppliers...",
                  onChanged: (value) {
                    controller.searchSuppliers(value ?? '');
                  },
                ),
              ),

              Obx(() {
                return controller.suppliersState.value.when(
                  loading: () => const Center(
                    child: Loader(),
                  ),

                  error: (error) => Center(child: ErrorTextWidget(msg: "No Internet Connection")),

                  success: (data) {
                    return Column(
                      children: [
                        _resultsHeader(
                          context,
                          cs: cs,
                          count: data.length,
                        ),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: data.length + (data.length ~/ 3), // Add space for ads
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                          itemBuilder: (_, index) {
                            // Show Ad every 3 items
                            if (index > 0 && index % 3 == 0) {
                              return const AdMobNative();
                            }
                            
                            // Adjust index for data
                            final itemIndex = index - (index ~/ 3);
                            if (itemIndex >= data.length) return const SizedBox();

                            final item = data[itemIndex];
                            return SupplierCard(
                              supplier: item,
                              onTap: () {
                                Get.toNamed(
                                  AppRoutes.waterDetails,
                                  arguments: item.id,
                                );
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },

                  none: () => const SizedBox(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _resultsHeader(BuildContext context,{
    required ColorScheme cs, required int count,
}) {
    final textTheme = context.textStyle;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count Suppliers Found Nearby',
              style: textTheme.titleSmall?.copyWith(
                fontSize: 15,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {},
            child: Row(
              children: [
                Text(
                  'Sort By',
                  style: textTheme.labelMedium?.copyWith(
                    color: cs.primary,
                    fontSize: 13,
                  ),
                ),
                Spacing.w4,
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: cs.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



class SupplierCard extends StatelessWidget {
  final SupplierModel supplier;
  final VoidCallback onTap;

  const SupplierCard({
    super.key,
    required this.supplier,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ImageWidget(
              url: supplier.imageUrl,
              height: 56, // 28 radius = 56 diameter
              width: 56,
              radius: 28,
              fit: BoxFit.cover,
              placeholder: 'assets/images/user_placeholder.png',
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    supplier.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    supplier.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 14,
                        color: context.customColors.warning,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        supplier.rating.toString(),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



Widget topBar(BuildContext context) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Row(
      children: [
        Expanded(
          child: LocationWrapper(
            realtime: false,
            child: (position, refresh) {
              final locationText = [
                position.nativeFullAddress,

              ]
                  .where(
                    (e) =>
                e.toString().trim().isNotEmpty,
              )
                  .join(", ");

              return  Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on,
                    color: context.colorScheme.primary,
                    size: 18,
                  ),

                  Spacing.w4,

                  Expanded(
                    child: Text(
                      locationText.isEmpty
                          ? "Current Location"
                          : locationText,
                      maxLines: 2,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  Spacing.w2,

                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: context.colorScheme.primary,
                  ),
                ],
              );
            },
          ),
        ),

      /*  GestureDetector(
          onTap: () {},
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none,
                size: 26,
                color: context.colorScheme.onSurface,
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.colorScheme.tertiary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),*/
      ],
    ),
  );
}


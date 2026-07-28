import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/network/ui_state.dart';
import 'package:water_kart/core/widgets/error_text_widget.dart';
import 'package:water_kart/core/widgets/loader.dart';
import 'package:water_kart/route/app_routes.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/spacing.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loction_wrapper.dart';
import '../../../core/widgets/search_text_field.dart';
import '../dashboard_controller.dart';
import '../data/model/product_list_model.dart';
/// @Created by Adarsh Tiwari on 6/17/2026
class HomeScreen extends GetView<DashboardController> {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              topBar(context),
              Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: () {
                    Get.toNamed(AppRoutes.search);
                  },
                  child: AbsorbPointer(
                    child: SearchTextField(
                      padding: EdgeInsets.zero,
                      controller: controller.searchController,
                      hint: "Search water suppliers...",
                      onChanged: (_) {},
                      onSubmitted: (_) {},
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CarouselSlider(
                      options: CarouselOptions(
                        aspectRatio: 16 / 8,
                        autoPlay: true,
                        autoPlayInterval: const Duration(seconds: 2),
                        viewportFraction: 1.0,
                        enlargeCenterPage: false,
                        onPageChanged: (index, reason) {
                          controller.currentBanner.value = index;
                        },
                      ),
                      items: controller.banners.map((imageUrl) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Obx(
                        () =>
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            controller.banners.length,
                                (index) =>
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 3),
                                  height: 8,
                                  width: controller.currentBanner.value == index
                                      ? 24
                                      : 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: controller.currentBanner.value ==
                                        index
                                        ? const Color(0xFF1565C0)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                          ),
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              _NearbyHeader(),
              Obx(
                    () =>
                    categoryChips(
                      context,
                      categories: controller.categories,
                      selectedIndex: controller.selectedCategory.value,
                      onTap: (index) {
                        controller.selectedCategory.value = index;
                      },
                    ),
              ),
              const SizedBox(height: 12),
              Obx((){
              return controller.suppliersState.value.when(
                    success: (data){
                      return   ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: data.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = data[index];
                          return _supplierCard(
                            context,
                            onTap: () {
                              Get.toNamed(AppRoutes.waterDetails, arguments: item.id,
                              );
                            }, data: item,
                          );
                        },
                      );
                    },
                    error: (error) => ErrorTextWidget(msg: 'No Internet Connection,',),
                    loading: ()=>Loader(),
                    none: ()=>SizedBox()
                );
              }),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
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

  /*        GestureDetector(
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
}






Widget categoryChips(BuildContext context, {
  required List<String> categories,
  required int selectedIndex,
  required void Function(int) onTap,
}) {
  return SizedBox(
    height: 38,
    child: ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final active = index == selectedIndex;

        return GestureDetector(
          onTap: () => onTap(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF1565C0) : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              categories[index],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : const Color(0xFF555555),
              ),
            ),
          ),
        );
      },
    ),
  );
}

///  NEARBY HEADER
class _NearbyHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Nearby Suppliers',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.toNamed(AppRoutes.search);
            },
            child: const Text(
              'View All',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF1565C0),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


Widget _supplierCard(BuildContext context, {
  required SupplierModel data,
  required void Function() onTap,

}) {
  return InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ImageWidget(
              url: data.imageUrl,
              radius: 12,
              fit: BoxFit.cover,
              placeholder: 'assets/images/water.jpg',
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '🏆 Best Seller',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF57F17),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 4),

                Text(
                  data.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Color(0xFFFFB300),
                    ),
                    const SizedBox(width: 2),
                    Text(data.rating.toString()),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Color(0xFF9E9E9E),
                    ),
                    const SizedBox(width: 2),
                    Text(data.distance),
                  ],
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 13,
                      color: Color(0xFF9E9E9E),
                    ),
                    const SizedBox(width: 4),
                    Text(data.deliveryTime),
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




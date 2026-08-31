import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';
import 'package:water_kart/core/network/ui_state.dart';
import 'package:water_kart/core/widgets/error_text_widget.dart';
import 'package:water_kart/core/widgets/loader.dart';
import 'package:water_kart/route/app_routes.dart';
import '../../../AdsService.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/services/ad_mob_service.dart';
import '../../../core/services/unity_ads_service.dart';
import '../../../core/utils/spacing.dart';
import '../../../core/widgets/ad_mob_banner.dart';
import '../../../core/widgets/ad_mob_native.dart';
import '../../../core/widgets/image_widget.dart';
import '../../../core/widgets/loction_wrapper.dart';
import '../../../core/widgets/search_text_field.dart';
import '../../../core/widgets/unity_ad_banner.dart';
import '../dashboard_controller.dart';
import '../data/model/product_list_model.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
/// Refactored for full responsiveness and adaptive grid.
/// Unity LevelPlay banner ad section added.

class HomeScreen extends GetView<DashboardController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top Bar
            SliverToBoxAdapter(child: topBar(context)),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.search),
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
            ),

            // Banners
            SliverToBoxAdapter(
              child: Column(
                children: [
                  CarouselSlider(
                    options: CarouselOptions(
                      aspectRatio: context.isTabletDevice ? 21 / 7 : 16 / 8,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      viewportFraction: context.isTabletDevice ? 0.8 : 1.0,
                      enlargeCenterPage: context.isTabletDevice,
                      onPageChanged: (index, reason) {
                        controller.currentBanner.value = index;
                      },
                    ),
                    items: controller.banners.map((imageUrl) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.isTabletDevice ? 8 : 16,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            imageUrl,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                        () => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.banners.length,
                            (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 6,
                          width: controller.currentBanner.value == index ? 20 : 6,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: controller.currentBanner.value == index
                                ? context.colorScheme.primary
                                : context.colorScheme.outline.withOpacityX(0.2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Rotating Hydration Fact
            SliverToBoxAdapter(
              child: _HydrationFactCard(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Flash Deal Timer
            SliverToBoxAdapter(
              child: _FlashDealTimer(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Hydration Tracker Widget
            SliverToBoxAdapter(
              child: _HydrationCompanion(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // --- New: Safety & Trust Section ---
            SliverToBoxAdapter(
              child: _SafetyTrustSection(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Referral Banner
            SliverToBoxAdapter(
              child: _ReferralBanner(),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Consumption Calculator
            SliverToBoxAdapter(
              child: _ConsumptionCalculator(),
            ),

            const SliverToBoxAdapter(child: Spacing.h24),

            // --- NEW: Google AdMob Banner ---
            const SliverToBoxAdapter(
              child: AdMobBanner(),
            ),

            // --- NEW: Unity Test Ad Banner ---
            const SliverToBoxAdapter(
              child: UnityAdBanner(),
            ),

            const SliverToBoxAdapter(child: Spacing.h24),

            // Trending Section (Header + List together in Obx)
            Obx(() {
              return controller.suppliersState.value.maybeWhen(
                success: (data) {
                  final trending = data.where((s) => s.rating >= 4.5).toList();
                  if (trending.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                  return SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionHeader(title: 'Trending Today', showViewAll: false),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 220,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: trending.length,
                            itemBuilder: (context, index) {
                              final item = trending[index];
                              return _trendingCard(context, item);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
                orElse: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              );
            }),
            const SliverToBoxAdapter(child: Spacing.h24),
            // Category Chips
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Nearby Suppliers',
                onViewAll: () => Get.toNamed(AppRoutes.search),
              ),
            ),
            const SliverToBoxAdapter(child: Spacing.h12),
            SliverToBoxAdapter(
              child: Obx(
                    () => categoryChips(
                  context,
                  categories: controller.categories,
                  selectedIndex: controller.selectedCategory.value,
                  onTap: (index) {
                    controller.selectedCategory.value = index;
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Suppliers List/Grid
            Obx(() {
              return controller.suppliersState.value.when(
                success: (data) {
                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: context.isTabletDevice ? 2 : 1,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        mainAxisExtent: (130 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5)).toDouble(),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          // Show Native Ad every 4 items for clean layout
                          if (index > 0 && index % 4 == 0) {
                            return const AdMobNative();
                          }
                          
                          // Adjust index for data list
                          final dataIndex = index - (index ~/ 4);
                          if (dataIndex >= data.length) return null;
                          
                          final item = data[dataIndex];
                          return _supplierCard(
                            context,
                            onTap: () {
                              UnityAdsService.showInterstitialAd(
                                onAdComplete: () {
                                  Get.toNamed(
                                    AppRoutes.waterDetails,
                                    arguments: item.id,
                                  );
                                },
                              );
                            },
                            data: item,
                          );
                        },
                        childCount: data.length + (data.length ~/ 4),
                      ),
                    ),
                  );
                },
                error: (error) => SliverToBoxAdapter(
                  child: ErrorTextWidget(
                    msg: 'Something went wrong. Please check your connection.',
                  ),
                ),
                loading: () => const SliverToBoxAdapter(child: Loader()),
                none: () => const SliverToBoxAdapter(child: SizedBox()),
              );
            }),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: LocationWrapper(
              realtime: false,
              child: (position, refresh) {
                final locationText = position.shortAddress;

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.colorScheme.primary.withOpacityX(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: context.colorScheme.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Your Location",
                            style: context.textStyle.labelSmall?.copyWith(
                              color: context.colorScheme.outline,
                              fontSize: 10,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  locationText.isEmpty
                                      ? "Select Location"
                                      : locationText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textStyle.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                                color: context.colorScheme.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          // Water Points Badge
          GestureDetector(
            onTap: () {
              UnityAdsService.showRewardedAd(
                onRewardEarned: () {
                  controller.waterPoints.value += 50;
                  Get.snackbar(
                    'Unity Reward Earned! 🥳', 
                    '50 WaterPoints added to your wallet',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: context.customColors.success,
                    colorText: Colors.white,
                  );
                },
                onAdFailed: () {
                  // Fallback to AdMob Rewarded
                  AdMobService.showRewardedAd(
                    onUserEarnedReward: (reward) {
                      controller.waterPoints.value += 50;
                      Get.snackbar(
                        'AdMob Reward Earned! 🥳', 
                        '50 WaterPoints added to your wallet',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: context.customColors.success,
                        colorText: Colors.white,
                      );
                    },
                    onAdFailed: () {
                      Get.snackbar(
                        'Ad Unavailable ⚠️', 
                        'Reward ad is currently loading. Please try again in a few seconds.',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                  );
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: context.customColors.warning.withOpacityX(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.customColors.warning.withOpacityX(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.stars_rounded, color: context.customColors.warning, size: 16),
                  const SizedBox(width: 6),
                  Obx(() => Text(
                    '${controller.waterPoints.value}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: context.customColors.warning,
                    ),
                  )),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerLowest,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.shadow.withOpacityX(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 24,
              color: context.colorScheme.onSurface,
            ),
          ),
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
    height: 44,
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
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? context.colorScheme.primary : context.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(22),
              boxShadow: active
                  ? [
                BoxShadow(
                  color: context.colorScheme.primary.withOpacityX(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ]
                  : [
                BoxShadow(
                  color: context.colorScheme.shadow.withOpacityX(0.03),
                  blurRadius: 4,
                )
              ],
            ),
            child: Text(
              categories[index],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? context.colorScheme.onPrimary : context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// --- Unity LevelPlay Banner Ad Section ---
/// Real LevelPlayBannerAdView widget (renders inline, not an overlay).
/// Ad Unit ID configured in AdsService (levelplay_ads_service.dart).
class _AdBannerSection extends StatefulWidget {
  const _AdBannerSection();

  @override
  State<_AdBannerSection> createState() => _AdBannerSectionState();
}

class _AdBannerSectionState extends State<_AdBannerSection> with LevelPlayBannerAdViewListener {
  final GlobalKey<LevelPlayBannerAdViewState> _bannerKey = GlobalKey<LevelPlayBannerAdViewState>();
  final LevelPlayAdSize _adSize = LevelPlayAdSize.BANNER;
  bool _adFailed = false;

  @override
  void initState() {
    super.initState();
    _initAd();
  }

  Future<void> _initAd() async {
    debugPrint('AdBannerSection: Waiting for LevelPlay init...');
    // Wait for the SDK to be initialized before loading the ad.
    final success = await AdsService.instance.onInitialized;
    if (success && mounted) {
      debugPrint('AdBannerSection: LevelPlay initialized, loading ad...');
      // Small delay to ensure the widget is fully settled in the layout.
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _bannerKey.currentState?.loadAd();
        }
      });
    } else {
      debugPrint('AdBannerSection: LevelPlay initialization failed or timed out.');
    }
  }

  @override
  void dispose() {
    _bannerKey.currentState?.destroy();
    super.dispose();
  }

  int _tapCount = 0;

  @override
  Widget build(BuildContext context) {
    if (_adFailed) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: InkWell(
          onTap: () {
            _tapCount++;
            if (_tapCount >= 3) {
              // Trigger the validation tool
              LevelPlay.validateIntegration();
              _tapCount = 0;
            }
          },
          child: Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [context.colorScheme.primary, context.colorScheme.primaryContainer],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                const Icon(Icons.local_offer_rounded, color: Colors.white),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Exclusive discounts on your first 5 orders!',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => _adFailed = false);
                    _initAd();
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        height: _adSize.height.toDouble(),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: LevelPlayBannerAdView(
          key: _bannerKey,
          adUnitId: AdsService.instance.bannerAdUnitId,
          adSize: _adSize,
          listener: this,
          placementName: 'HomeScreenBanner',
        ),
      ),
    );
  }

  @override
  void onAdClicked(LevelPlayAdInfo adInfo) {
    debugPrint('Home banner clicked');
  }

  @override
  void onAdCollapsed(LevelPlayAdInfo adInfo) {}

  @override
  void onAdDisplayFailed(LevelPlayAdInfo adInfo, LevelPlayAdError error) {
    debugPrint('Home banner display failed: ${error.errorMessage} (Code: ${error.errorCode})');
    if (mounted) setState(() => _adFailed = true);
  }

  @override
  void onAdDisplayed(LevelPlayAdInfo adInfo) {
    debugPrint('Home banner displayed');
    if (mounted) setState(() => _adFailed = false);
  }

  @override
  void onAdExpanded(LevelPlayAdInfo adInfo) {}

  @override
  void onAdLeftApplication(LevelPlayAdInfo adInfo) {}

  @override
  void onAdLoadFailed(LevelPlayAdError error) {
    debugPrint('Home banner load failed: ${error.errorMessage} (Code: ${error.errorCode})');
    if (mounted) setState(() => _adFailed = true);
  }

  @override
  void onAdLoaded(LevelPlayAdInfo adInfo) {
    debugPrint('Home banner loaded successfully');
    if (mounted) {
      setState(() {
        _adFailed = false;
      });
    }
  }
}

class _ConsumptionCalculator extends StatefulWidget {
  @override
  State<_ConsumptionCalculator> createState() => _ConsumptionCalculatorState();
}

class _ConsumptionCalculatorState extends State<_ConsumptionCalculator> {
  double _familySize = 2;

  @override
  Widget build(BuildContext context) {
    int jarsNeeded = ((_familySize * 2 * 30) / 20).ceil(); // 2L per person per day

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jar Planner 📊',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Estimate your monthly 20L jar requirements.',
              style: TextStyle(fontSize: 12, color: context.colorScheme.outline),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Family Size: ${_familySize.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                Expanded(
                  child: Slider(
                    value: _familySize,
                    min: 1,
                    max: 10,
                    divisions: 9,
                    onChanged: (v) => setState(() => _familySize = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withOpacityX(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'You need approx $jarsNeeded jars (20L) per month.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyTrustSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _trustItem(context, Icons.security_rounded, 'Verified', Colors.blue),
          const SizedBox(width: 12),
          _trustItem(context, Icons.qr_code_scanner_rounded, 'Scan Purity', Colors.purple, onTap: () {
            Get.snackbar('QR Scanner', 'Opening purity scanner...', snackPosition: SnackPosition.BOTTOM);
          }),
          const SizedBox(width: 12),
          _trustItem(context, Icons.support_agent_rounded, '24/7 Support', Colors.green),
        ],
      ),
    );
  }

  Widget _trustItem(BuildContext context, IconData icon, String label, Color color, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacityX(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacityX(0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              FittedBox(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlashDealTimer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.colorScheme.errorContainer.withOpacityX(0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colorScheme.error.withOpacityX(0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, color: context.colorScheme.error, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Flash Sale Ends In:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text('Get 20% off on all 20L jars', style: TextStyle(fontSize: 11, color: context.colorScheme.onErrorContainer)),
                ],
              ),
            ),
            _timerUnit('02'),
            const Text(' : ', style: TextStyle(fontWeight: FontWeight.bold)),
            _timerUnit('45'),
            const Text(' : ', style: TextStyle(fontWeight: FontWeight.bold)),
            _timerUnit('12'),
          ],
        ),
      ),
    );
  }

  Widget _timerUnit(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, fontFamily: 'monospace'),
      ),
    );
  }
}

class _HydrationFactCard extends GetView<DashboardController> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        onTap: controller.nextFact,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.primary.withOpacityX(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.colorScheme.primary.withOpacityX(0.1)),
          ),
          child: Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: context.colorScheme.primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => Text(
                  controller.hydrationFacts[controller.currentFactIndex.value],
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: context.colorScheme.primary.withOpacityX(0.8),
                  ),
                )),
              ),
              Icon(Icons.refresh_rounded, color: context.colorScheme.primary.withOpacityX(0.5), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _HydrationCompanion extends GetView<DashboardController> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.colorScheme.primary,
              context.colorScheme.primary.withOpacityX(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.primary.withOpacityX(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hydration Companion 💧',
                        style: context.textStyle.titleMedium?.copyWith(
                          color: context.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Keep track of your daily water intake',
                        style: context.textStyle.labelSmall?.copyWith(
                          color: context.colorScheme.onPrimary.withOpacityX(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacityX(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Obx(() => Text(
                    '${(controller.consumedWater.value / 1000).toStringAsFixed(1)}L / ${(controller.dailyGoal.value / 1000).toStringAsFixed(1)}L',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  )),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Obx(() {
              final progress = (controller.consumedWater.value / controller.dailyGoal.value).clamp(0.0, 1.0);
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: Colors.white.withOpacityX(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress > 0.8 ? Colors.greenAccent : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _intakeBtn(context, '250ml', 250)),
                      Spacing.w8,
                      Expanded(child: _intakeBtn(context, '500ml', 500)),
                      Spacing.w8,
                      Expanded(child: _intakeBtn(context, '1L Glass', 1000)),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _intakeBtn(BuildContext context, String label, int amount) {
    return InkWell(
      onTap: () => controller.logWater(amount),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: context.colorScheme.onPrimary.withOpacityX(0.9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          '+ $label',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.colorScheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _ReferralBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colorScheme.secondary.withOpacityX(0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Refer & Earn ₹100 💸',
                    style: context.textStyle.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Invite your neighbors and get free water credits.',
                    style: context.textStyle.bodySmall?.copyWith(
                      color: context.colorScheme.onSecondaryContainer.withOpacityX(0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Get.toNamed(AppRoutes.referAndEarn),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.colorScheme.secondary,
                      foregroundColor: context.colorScheme.onSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Invite Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            InkWell(
              onTap: () => Get.toNamed(AppRoutes.referAndEarn),
              child: Icon(Icons.people_alt_rounded, size: 60, color: context.colorScheme.secondary.withOpacityX(0.2)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool showViewAll;
  final VoidCallback? onViewAll;

  const _SectionHeader({required this.title, this.showViewAll = true, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: context.colorScheme.primary,
              ),
            ),
          ),
          if (showViewAll)
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'View All',
                style: TextStyle(
                  fontSize: 14,
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget _trendingCard(BuildContext context, SupplierModel item) {
  return GestureDetector(
    onTap: () => Get.toNamed(AppRoutes.waterDetails, arguments: item.id),
    child: Container(
      width: 170,
      margin: const EdgeInsets.only(right: 16,bottom: 15),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacityX(0.06), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(width:double.infinity,height: 100,child: ImageWidget(url: item.imageUrl, height: 110, width: double.infinity, fit: BoxFit.cover)),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.colorScheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('HOT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                12,
                10,
                12,
                12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('₹${item.price.round()}', style: TextStyle(color: context.colorScheme.primary, fontWeight: FontWeight.w900)),
                      Row(
                        children: [
                          Icon(Icons.star_rounded, size: 14, color: context.customColors.warning),
                          const SizedBox(width: 4),
                          Text(item.rating.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _supplierCard(BuildContext context, {
  required SupplierModel data,
  required void Function() onTap,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ImageWidget(
              url: data.imageUrl,
              width: 86,
              height: 86,
              fit: BoxFit.cover,
              placeholder: 'assets/images/water.jpg',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:  TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: context.colorScheme.primary,
                        ),
                      ),
                    ),
                    Spacing.h8,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: context.customColors.warning.withOpacityX(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, size: 14, color: context.customColors.warning),
                          const SizedBox(width: 2),
                          Text(
                            data.rating.toString(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: context.customColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  data.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colorScheme.outline,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _infoBadge(context,Icons.timer_outlined, data.deliveryTime),
                    _infoBadge(context,Icons.location_on_outlined, data.distance),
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

Widget _infoBadge(BuildContext context,IconData icon, String label) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: context.colorScheme.outline),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: context.colorScheme.outline,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:water_kart/core/common_controller.dart';
import 'package:water_kart/modules/dashboard/data/model/user_profile.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/route/app_routes.dart';

import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/common_methods.dart';
import '../../../core/widgets/ad_mob_banner.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 8),
            _buildSubscriptionStatusCard(context),
            const SizedBox(height: 12),

            _buildSectionCard(
              context,
              title: 'Account',
              items: [
                TileData(
                  icon: Icons.inventory_2_outlined,
                  iconColor: context.colorScheme.primary,
                  label: 'My Orders',
                  subtitle: 'View order history and track deliveries',
                  onTap: () {
                    Get.toNamed(AppRoutes.myOrderDetails);
                  },
                ),
                TileData(
                  icon: Icons.location_on_outlined,
                  iconColor: context.customColors.success,
                  label: 'Saved Addresses',
                  subtitle: 'Manage delivery locations',
                  onTap: (){
                    Get.toNamed(AppRoutes.savedAddress);
                  },
                ),

                TileData(
                  icon: Icons.credit_card_outlined,
                  iconColor: context.colorScheme.tertiary,
                  label: 'Wallet & Payments',
                  subtitle: 'Manage payment methods',
                  onTap: (){
                    Get.toNamed(AppRoutes.wallet);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              context,
              title: 'Preferences',
              items: [
                TileData(
                  icon: Icons.brightness_6_rounded,
                  iconColor: context.colorScheme.tertiary,
                  label: 'App Theme (God Mode)',
                  subtitle: 'Switch between Light, Dark, or System',
                  onTap: () => _showThemeBottomSheet(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              context,
              title: 'Services & Support',
              items: [
                TileData(
                  icon: Icons.water_drop_outlined,
                  iconColor: context.colorScheme.primary,
                  label: 'Subscription Plans',
                  subtitle: 'Monthly water delivery plans',
                  onTap: () {
                    Get.toNamed(AppRoutes.subscription);
                  },
                ),
                TileData(
                  icon: Icons.headset_mic_outlined,
                  iconColor: context.customColors.info,
                  label: 'Help & Support (24/7)',
                  subtitle: 'Toll-free call, WhatsApp & live agent',
                  onTap: () {
                    Get.toNamed(AppRoutes.support);
                  },
                ),
                TileData(
                  icon: Icons.group_outlined,
                  iconColor: context.customColors.success,
                  label: 'Refer & Earn',
                  subtitle: 'Invite friends and earn rewards',
                  onTap: () {
                    Get.toNamed(AppRoutes.referAndEarn);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildLogoutButton(context),
            const SizedBox(height: 24),

            // --- NEW: Ad Section in Profile ---
            const AdMobBanner(),
            
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: context.colorScheme.surfaceContainerLowest,
      elevation: 0,
      scrolledUnderElevation: 2,
      shadowColor: context.colorScheme.shadow.withOpacityX(0.12),
      centerTitle: true,
      title: const Text(
        'My Profile',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Obx(() {
      final user = CommonController.to.userData.value;

      final name = user?.name ?? 'Guest User';
      final mobile = user?.mobile ?? '';
      final email = user?.email ?? '';


      final initials = name.isNotEmpty
          ? name
          .trim()
          .split(' ')
          .take(2)
          .map((e) => e[0].toUpperCase())
          .join()
          : 'GU';

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.primary.withOpacityX(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.colorScheme.primary,
                        context.colorScheme.primary.withOpacityX(0.7),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: Column(
                  children: [
                    /// Avatar
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              context.colorScheme.primary,
                              context.colorScheme.primary.withOpacityX(0.7),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: context.colorScheme.primary.withOpacityX(.25),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Container(
                          width: 82,
                          height: 82,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.colorScheme.surfaceContainerLowest,
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                foreground: Paint()
                                  ..shader = LinearGradient(
                                    colors: [
                                      context.colorScheme.primary,
                                      context.colorScheme.primary.withOpacityX(0.7),
                                    ],
                                  ).createShader(
                                    const Rect.fromLTWH(0, 0, 80, 40),
                                  ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    /// Name
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyle.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    /// Mobile
                    if (mobile.isNotEmpty)
                      Text(
                        mobile,
                        style: context.textStyle.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                    const SizedBox(height: 2),

                    /// Email
                    if (email.isNotEmpty)
                      Text(
                        email,
                        style: context.textStyle.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

/*  Widget _buildQuickStats() {
    final stats = [
      _StatData('💧', '125', 'Total\nOrders'),
      _StatData('🚚', '120', 'Deliveries'),
      _StatData('⭐', '580', 'Reward\nPoints'),
      _StatData('❤️', '8', 'Favorite\nSuppliers'),
    ];

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: stats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = stats[i];
          return Container(
            width: 88,
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _primary.withOpacity(0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(s.emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text(
                  s.value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    color: _textSecondary,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }*/

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required List<TileData> items,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.05),
            blurRadius: 16,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: context.colorScheme.surfaceContainerLowest,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: context.colorScheme.primary,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            ...items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  _buildMenuTile(context, e.value),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: 58,
                      endIndent: 18,
                      color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                    ),
                ],
              );
            }),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, TileData data) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: data.iconColor.withOpacityX(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(data.icon, color: data.iconColor, size: 20),
      ),
      title: Text(
        data.label,
        style:  TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: context.colorScheme.primary,
        ),
      ),
      subtitle: Text(
        data.subtitle,
        style:  TextStyle(
          fontSize: 11.5,
          color: context.colorScheme.inverseSurface,
          height: 1.4,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFFBDBDBD),
        size: 22,
      ),

      onTap: data.onTap,
    );
  }

 /* Widget _buildSettingsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Text(
              'SETTINGS',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _primary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          // Notifications toggle
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 2,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF57C00).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: Color(0xFFF57C00),
                size: 20,
              ),
            ),
            title: const Text(
              'Notifications',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            subtitle: const Text(
              'Order updates & offers',
              style: TextStyle(fontSize: 11.5, color: _textSecondary),
            ),
            trailing: Switch(
              value: true,
              onChanged: (_) {},
              activeColor: _primary,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const Divider(height: 1, indent: 58, endIndent: 18, color: _divider),

          // Language
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 2,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF00897B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.language_outlined,
                color: Color(0xFF00897B),
                size: 20,
              ),
            ),
            title: const Text(
              'Language',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            subtitle: const Text(
              'English',
              style: TextStyle(fontSize: 11.5, color: _textSecondary),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFBDBDBD),
              size: 22,
            ),
            onTap: () {},
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }*/

  Widget _buildSubscriptionStatusCard(BuildContext context) {
    return Obx(() {
      final sub = CommonController.to.activeSubscription.value;
      final bool hasActiveSub = sub != null;

      // Extract duration days
      int totalDays = 30;
      final durationStr = sub?['subscription_duration']?.toString() ?? '';
      if (durationStr.contains('7')) totalDays = 7;
      if (durationStr.contains('15')) totalDays = 15;
      if (durationStr.contains('3')) totalDays = 90;

      // Calculate remaining days
      int remainingDays = 0;
      double progress = 0.0;

      if (hasActiveSub) {
        final createdAt = sub['created_at'] != null
            ? DateTime.tryParse(sub['created_at']) ?? DateTime.now()
            : DateTime.now();
        final diff = DateTime.now().difference(createdAt).inDays;
        remainingDays = (totalDays - diff).clamp(0, totalDays);
        progress = remainingDays / totalDays;
      }

      final frequency = sub?['subscription_frequency'] ?? 'Daily';
      final waterName = sub?['water_name'] ?? 'Premium Water';

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasActiveSub
                ? context.colorScheme.primary.withOpacityX(0.4)
                : context.colorScheme.outlineVariant.withOpacityX(0.5),
            width: hasActiveSub ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.primary.withOpacityX(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: hasActiveSub
                            ? context.colorScheme.primary.withOpacityX(0.12)
                            : context.colorScheme.outline.withOpacityX(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        hasActiveSub ? Icons.workspace_premium_rounded : Icons.water_drop_outlined,
                        color: hasActiveSub ? context.colorScheme.primary : context.colorScheme.outline,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subscription Status',
                          style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          hasActiveSub ? '$frequency $waterName Plan' : 'No active subscription',
                          style: context.textStyle.bodySmall?.copyWith(
                            color: context.colorScheme.outline,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: hasActiveSub
                        ? context.customColors.success.withOpacityX(0.12)
                        : context.colorScheme.outline.withOpacityX(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasActiveSub ? 'ACTIVE ⚡' : 'INACTIVE',
                        style: TextStyle(
                          color: hasActiveSub ? context.customColors.success : context.colorScheme.outline,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            if (hasActiveSub) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.colorScheme.primary.withOpacityX(0.05),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Plan Duration', style: TextStyle(fontSize: 12, color: context.colorScheme.outline)),
                        Text('$totalDays Days Subscribed', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Days Remaining', style: TextStyle(fontSize: 12, color: context.colorScheme.outline)),
                        Text('$remainingDays Days Left', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: context.colorScheme.primary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: context.colorScheme.outlineVariant.withOpacityX(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(context.colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
           /*   const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.repeat_rounded, size: 14, color: context.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text('$frequency Delivery', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.colorScheme.outline)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.subscription),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: const Text('Manage', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),*/
            ] else ...[
              Text(
                'Subscribe to daily water delivery and save up to 20% on every order.',
                style: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline, fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.subscription),
                  icon: const Icon(Icons.water_drop_rounded, size: 18),
                  label: const Text('Get Subscription Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        onPressed: () {
          showLogoutDialog( context: context,);
        },
        icon: const Icon(
          Icons.logout_rounded,
          color: Color(0xFFD32F2F),
          size: 20,
        ),
        label: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFFD32F2F),
            letterSpacing: 0.3,
          ),
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          side: const BorderSide(color: Color(0xFFD32F2F), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: const Color(0xFFFFF5F5),
        ),
      ),
    );
  }

  void _showThemeBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose App Theme',
              style: context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Select how Water Kart looks to you',
              style: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline),
            ),
            const SizedBox(height: 20),
            Obx(() {
              final currentMode = CommonController.to.themeMode.value;
              return Column(
                children: [
                  _themeOptionTile(
                    context,
                    title: 'Light Mode',
                    subtitle: 'Clean and bright aesthetic',
                    icon: Icons.light_mode_rounded,
                    isSelected: currentMode == ThemeMode.light,
                    onTap: () {
                      CommonController.to.changeThemeMode(ThemeMode.light);
                      Get.back();
                    },
                  ),
                  const SizedBox(height: 8),
                  _themeOptionTile(
                    context,
                    title: 'Dark Mode',
                    subtitle: 'Easy on the eyes in the dark',
                    icon: Icons.dark_mode_rounded,
                    isSelected: currentMode == ThemeMode.dark,
                    onTap: () {
                      CommonController.to.changeThemeMode(ThemeMode.dark);
                      Get.back();
                    },
                  ),
                  const SizedBox(height: 8),
                  _themeOptionTile(
                    context,
                    title: 'System Default',
                    subtitle: 'Follows your device settings automatically',
                    icon: Icons.brightness_auto_rounded,
                    isSelected: currentMode == ThemeMode.system,
                    onTap: () {
                      CommonController.to.changeThemeMode(ThemeMode.system);
                      Get.back();
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _themeOptionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? context.colorScheme.primary.withOpacityX(0.1) 
              : context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected 
                ? context.colorScheme.primary 
                : context.colorScheme.outlineVariant.withOpacityX(0.4),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon, 
              color: isSelected ? context.colorScheme.primary : context.colorScheme.outline,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? context.colorScheme.primary : context.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: context.colorScheme.primary,
              ),
          ],
        ),
      ),
    );
  }

  /*  Widget _buildAppInfo() {
    return Column(
      children: [
        // Logo
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.water_drop, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              'WaterKart',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _primary,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Pure Water Delivered To Your Doorstep',
          style: TextStyle(
            fontSize: 12,
            color: _textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Version 1.0.0',
          style: TextStyle(fontSize: 11, color: _textSecondary.withOpacity(0.7)),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Privacy Policy',
                style: TextStyle(fontSize: 12, color: _primaryLight, fontWeight: FontWeight.w500),
              ),
            ),
            Text('•', style: TextStyle(color: _textSecondary.withOpacity(0.5))),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Terms & Conditions',
                style: TextStyle(fontSize: 12, color: _primaryLight, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ],
    );
  }*/
}

// ── Data Models ───────────────────────────────────────────────────────────────

class TileData extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;

  const TileData({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withOpacityX(.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyle.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textStyle.bodySmall?.copyWith(
            color: Colors.grey.shade600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, size: 20),
      ),
    );
  }
}

class _StatData {
  final String emoji;
  final String value;
  final String label;

  const _StatData(this.emoji, this.value, this.label);
}

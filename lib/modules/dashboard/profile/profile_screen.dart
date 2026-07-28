import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:water_kart/core/common_controller.dart';
import 'package:water_kart/modules/dashboard/data/model/user_profile.dart';
import 'package:water_kart/route/app_routes.dart';

import '../../../core/utils/common_methods.dart';

/// @Created by Adarsh Tiwari on 6/17/2026
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color _primary = Color(0xFF1565C0);
  static const Color _surface = Color(0xFFF8FAFF);
  static const Color _cardBg = Colors.white;
  static const Color _textPrimary = Color(0xFF0D1B2A);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _divider = Color(0xFFF0F4FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 12),


            _buildSectionCard(
              title: 'Account',
              items: [
                TileData(
                  icon: Icons.inventory_2_outlined,
                  iconColor: const Color(0xFF1565C0),
                  label: 'My Orders',
                  subtitle: 'View order history and track deliveries',
                  onTap: () {
                    Get.toNamed(AppRoutes.myOrderDetails);
                  },
                ),
                TileData(
                  icon: Icons.location_on_outlined,
                  iconColor: const Color(0xFF00897B),
                  label: 'Saved Addresses',
                  subtitle: 'Manage delivery locations',
                  onTap: (){
                    Get.toNamed(AppRoutes.savedAddress);
                  },
                ),

                TileData(
                  icon: Icons.credit_card_outlined,
                  iconColor: const Color(0xFF7B1FA2),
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
              title: 'Services',
              items: [
                TileData(
                  icon: Icons.water_drop_outlined,
                  iconColor: const Color(0xFF0288D1),
                  label: 'Subscription Plans',
                  subtitle: 'Monthly water delivery plans',
                  onTap: () {
                    Get.toNamed(AppRoutes.subscription);
                  },
                ),

                TileData(
                  icon: Icons.group_outlined,
                  iconColor: const Color(0xFF388E3C),
                  label: 'Refer & Earn',
                  subtitle: 'Invite friends and earn rewards',
                  onTap: () {
                    showComingSoonDialog();
                  },

                ),
              ],
            ),
            const SizedBox(height: 12),
          /*  _buildSectionCard(
              title: 'Support',
              items: [
                TileData(
                  icon: Icons.help_outline,
                  iconColor: const Color(0xFF0277BD),
                  label: 'Help Center',
                  subtitle: 'Get help and support',
                ),
                TileData(
                  icon: Icons.phone_outlined,
                  iconColor: const Color(0xFF2E7D32),
                  label: 'Contact Us',
                  subtitle: 'Reach our support team',
                ),
                TileData(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFF6D4C41),
                  label: 'FAQs',
                  subtitle: 'Common questions and answers',
                ),
              ],
            ),*/
      /*      const SizedBox(height: 12),
            _buildSettingsCard(),
            const SizedBox(height: 20),*/
            _buildLogoutButton(context),
            const SizedBox(height: 24),
            //_buildAppInfo(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 2,
      shadowColor: Colors.black12,
      centerTitle: true,
      title: const Text(
        'My Profile',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: _textPrimary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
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
          color: _cardBg,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _primary.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 72,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1565C0),
                      Color(0xFF42A5F5),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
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
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF1565C0),
                            Color(0xFF42A5F5),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _primary.withOpacity(.25),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              foreground: Paint()
                                ..shader = const LinearGradient(
                                  colors: [
                                    Color(0xFF1565C0),
                                    Color(0xFF42A5F5),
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
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _textPrimary,
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// Mobile
                  if (mobile.isNotEmpty)
                    Text(
                      mobile,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                  const SizedBox(height: 2),

                  /// Email
                  if (email.isNotEmpty)
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                      ),
                    ),


                ],
              ),
            ),
          ],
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

  Widget _buildSectionCard({
    required String title,
    required List<TileData> items,
  }) {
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
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _primary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ...items.asMap().entries.map((e) {
            final isLast = e.key == items.length - 1;
            return Column(
              children: [
                _buildMenuTile(e.value),
                if (!isLast)
                  const Divider(
                    height: 1,
                    indent: 58,
                    endIndent: 18,
                    color: _divider,
                  ),
              ],
            );
          }),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildMenuTile(TileData data) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: data.iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(data.icon, color: data.iconColor, size: 20),
      ),
      title: Text(
        data.label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _textPrimary,
        ),
      ),
      subtitle: Text(
        data.subtitle,
        style: const TextStyle(
          fontSize: 11.5,
          color: _textSecondary,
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

  Widget _buildSettingsCard() {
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
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}

class _StatData {
  final String emoji;
  final String value;
  final String label;

  const _StatData(this.emoji, this.value, this.label);
}

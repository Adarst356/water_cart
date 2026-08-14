import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:water_kart/core/theme/theme_extensions.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/utils/spacing.dart';
import 'package:water_kart/core/widgets/rounded_button.dart';

import 'refer_and_earn_controller.dart';

/// Refer & Earn Screen
///
/// Designed for:
/// - Small phones
/// - Large phones
/// - Tablets
/// - Portrait / landscape
/// - Small / large system font sizes
/// - Light / dark theme
/// - Long dynamic text
/// - Dynamic referral code
/// - Dynamic stats
class ReferAndEarnScreen extends GetView<ReferAndEarnController> {
  const ReferAndEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: const Text(
            'Refer & Earn',
            maxLines: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroSection(context),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        20,
                        16,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatsGrid(context),

                          const SizedBox(height: 28),

                          _buildReferralCodeCard(context),

                          const SizedBox(height: 28),

                          _buildShareSection(context),

                          const SizedBox(height: 28),

                          _buildStepByStep(context),

                          const SizedBox(height: 28),

                          _buildNote(context),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HERO
  // ---------------------------------------------------------------------------

  Widget _buildHeroSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        24,
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.05),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 140,
            child: Lottie.asset(
              'assets/json/reward_anim.json',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) {
                return FittedBox(
                  fit: BoxFit.contain,
                  child: Icon(
                    Icons.card_giftcard_rounded,
                    size: 80,
                    color: context.colorScheme.primary,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                'Earn ₹100 Reward',
                maxLines: 1,
                textAlign: TextAlign.center,
                style: context.textStyle.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: context.colorScheme.primary,
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Invite friends to join the purity revolution!',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            softWrap: true,
            textAlign: TextAlign.center,
            style: context.textStyle.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STATS
  // ---------------------------------------------------------------------------

  Widget _buildStatsGrid(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 20,
        ),
        child: Obx(
              () => Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _statItem(
                  context,
                  'Earned',
                  '₹${controller.totalEarned.value}',
                  context.customColors.success,
                ),
              ),

              _vDivider(context),

              Expanded(
                child: _statItem(
                  context,
                  'Pending',
                  '${controller.pendingReferrals.value}',
                  Colors.orange,
                ),
              ),

              _vDivider(context),

              Expanded(
                child: _statItem(
                  context,
                  'Success',
                  '${controller.successfulReferrals.value}',
                  context.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statItem(
      BuildContext context,
      String label,
      String value,
      Color color,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: context.textStyle.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ),
          ),

          const SizedBox(height: 4),

          SizedBox(
            width: double.infinity,
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textStyle.labelSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(
        horizontal: 4,
      ),
      color: context.colorScheme.outlineVariant.withOpacityX(0.5),
    );
  }

  // ---------------------------------------------------------------------------
  // REFERRAL CODE
  // ---------------------------------------------------------------------------

  Widget _buildReferralCodeCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          context,
          'YOUR UNIQUE REFERRAL CODE',
        ),

        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: context.colorScheme.secondary.withOpacityX(0.35),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colorScheme.primary.withOpacityX(0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Obx(
                      () => SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        controller.referralCode.value,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: context.textStyle.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: context.colorScheme.onPrimary.withAlpha(255),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: controller.copyCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colorScheme.primary,
                    foregroundColor: context.colorScheme.onPrimary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                    minimumSize: const Size(
                      0,
                      44,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'COPY',
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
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
  }

  // ---------------------------------------------------------------------------
  // SHARE SECTION
  // ---------------------------------------------------------------------------

  Widget _buildShareSection(BuildContext context) {
    final socials = <_SocialItem>[
      const _SocialItem(
        icon: Icons.chat_bubble_outline_rounded,
        label: 'WhatsApp',
        color: Colors.green,
      ),
      const _SocialItem(
        icon: Icons.camera_alt_outlined,
        label: 'Instagram',
        color: Colors.purple,
      ),
      const _SocialItem(
        icon: Icons.facebook_outlined,
        label: 'Facebook',
        color: Colors.blue,
      ),
      const _SocialItem(
        icon: Icons.sms_outlined,
        label: 'SMS',
        color: Colors.orange,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          context,
          'QUICK SHARE',
        ),

        const SizedBox(height: 16),

        LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;

            final itemWidth = availableWidth >= 360
                ? 72.0
                : availableWidth >= 300
                ? 64.0
                : 60.0;

            return Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.start,
              spacing: 8,
              runSpacing: 16,
              children: socials.map(
                    (social) {
                  return SizedBox(
                    width: itemWidth,
                    child: _socialIcon(
                      context,
                      social.icon,
                      social.label,
                      social.color,
                    ),
                  );
                },
              ).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _socialIcon(
      BuildContext context,
      IconData icon,
      String label,
      Color color,
      ) {
    return InkWell(
      onTap: controller.shareReferral,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacityX(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacityX(0.15),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textStyle.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEPS
  // ---------------------------------------------------------------------------

  Widget _buildStepByStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          context,
          'HOW IT WORKS?',
        ),

        const SizedBox(height: 24),

        ...controller.steps.asMap().entries.map(
              (entry) => _buildStepRow(
            context,
            entry.key + 1,
            entry.value,
          ),
        ),
      ],
    );
  }

  Widget _buildStepRow(
      BuildContext context,
      int step,
      Map<String, String> data,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 24,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircleAvatar(
              backgroundColor: context.colorScheme.primary,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$step',
                  style: TextStyle(
                    color: context.colorScheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: context.textStyle.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  data['desc'] ?? '',
                  softWrap: true,
                  style: context.textStyle.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // NOTE
  // ---------------------------------------------------------------------------

  Widget _buildNote(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.customColors.info.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: context.customColors.info.withOpacityX(0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: context.customColors.info,
            size: 20,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Your friend must complete their first successful order for you to earn.',
              softWrap: true,
              style: context.textStyle.bodySmall?.copyWith(
                color: context.customColors.info,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------

  Widget _buildSectionTitle(
      BuildContext context,
      String title,
      ) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          maxLines: 1,
          style: context.textStyle.labelSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: context.colorScheme.onSurfaceVariant,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BOTTOM BAR
  // ---------------------------------------------------------------------------

  Widget _buildBottomBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12,
        ),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: context.colorScheme.outlineVariant.withOpacityX(0.5),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.shadow.withOpacityX(0.06),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: RoundedButton(
            text: 'INVITE NOW',
            onPressed: controller.shareReferral,
            width: double.infinity,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SOCIAL MODEL
// -----------------------------------------------------------------------------

class _SocialItem {
  final IconData icon;
  final String label;
  final Color color;

  const _SocialItem({
    required this.icon,
    required this.label,
    required this.color,
  });
}
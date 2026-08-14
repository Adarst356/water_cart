import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:water_kart/core/theme/theme_extensions.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/utils/spacing.dart';
import 'package:water_kart/core/widgets/rounded_button.dart';
import 'refer_and_earn_controller.dart';

class ReferAndEarnScreen extends GetView<ReferAndEarnController> {
  const ReferAndEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Immersive Animated Header
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: context.colorScheme.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.colorScheme.primary,
                      context.colorScheme.primary.withOpacityX(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    // Decorative Background Shapes
                    Positioned(
                      top: -40,
                      right: -40,
                      child: CircleAvatar(
                        radius: 100,
                        backgroundColor: Colors.white.withOpacityX(0.1),
                      ),
                    ),
                    Positioned(
                      bottom: 40,
                      left: -20,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white.withOpacityX(0.05),
                      ),
                    ),

                    // Main Header Content
                    Center(
                      child: SafeArea(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              child: Lottie.asset(
                                'assets/json/reward_anim.json',
                                height: 160,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.card_giftcard_rounded,
                                  size: 100,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Refer & Earn ₹100',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: context.textStyle.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -1,
                              ),
                            ),
                            Text(
                              'Pure water, shared rewards.',
                              style: context.textStyle.bodyMedium?.copyWith(
                                color: Colors.white.withOpacityX(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Overlapping Stats Card
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, 20),
              child: _buildStatsCard(context),
            ),
          ),

          // 3. Referral Ticket UI
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SHARE YOUR UNIQUE CODE',
                    style: context.textStyle.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: context.colorScheme.outline,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildReferralTicket(context),

                  const SizedBox(height: 40),

                  // Quick Social Share Buttons
                  Text(
                    'QUICK SHARE',
                    style: context.textStyle.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: context.colorScheme.outline,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSocialGrid(context),

                  const SizedBox(height: 48),

                  // How it works
                  Text(
                    'HOW IT WORKS?',
                    style: context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 24),
                  ...controller.steps.asMap().entries.map((entry) {
                    return _buildStepItem(context, entry.key + 1, entry.value);
                  }),

                  const SizedBox(height: 32),
                  _buildEligibilityNote(context),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildStatsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 24,
          horizontal: 16,
        ),
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacityX(0.12),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Obx(
              () => Row(
            children: [
              Expanded(
                child: _statItem(
                  context,
                  'EARNED',
                  '₹${controller.totalEarned.value}',
                  Icons.account_balance_wallet_rounded,
                  Colors.green,
                ),
              ),

              _vDivider(context),

              Expanded(
                child: _statItem(
                  context,
                  'PENDING',
                  '${controller.pendingReferrals.value}',
                  Icons.hourglass_empty_rounded,
                  Colors.orange,
                ),
              ),

              _vDivider(context),

              Expanded(
                child: _statItem(
                  context,
                  'SUCCESS',
                  '${controller.successfulReferrals.value}',
                  Icons.check_circle_rounded,
                  Colors.blue,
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
      IconData icon,
      Color color,
      ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacityX(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(height: 12),

        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.textStyle.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),

        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.textStyle.labelSmall?.copyWith(
            color: context.colorScheme.outline,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
  Widget _vDivider(BuildContext context) {
    return Container(height: 40, width: 1, color: context.colorScheme.outlineVariant.withOpacityX(0.4));
  }

  Widget _buildReferralTicket(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.withOpacityX(0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colorScheme.primary.withOpacityX(0.15), width: 1.5),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ticket Holes
          Positioned(left: -42, top: 0, bottom: 0, child: Center(child: CircleAvatar(radius: 10, backgroundColor: context.colorScheme.surface))),
          Positioned(right: -42, top: 0, bottom: 0, child: Center(child: CircleAvatar(radius: 10, backgroundColor: context.colorScheme.surface))),

          Row(
            children: [
              Expanded(
                child: Obx(
                      () => Text(
                    controller.referralCode.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.textStyle.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Container(
                height: 40,
                width: 1.5,
                color: context.colorScheme.primary.withOpacityX(0.2),
              ),

              const SizedBox(width: 8),

              IconButton(
                onPressed: controller.copyCode,
                icon: Icon(
                  Icons.copy_all_rounded,
                  color: context.colorScheme.primary,
                  size: 26,
                ),
                tooltip: 'Copy referral code',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSocialGrid(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      children: [
        _socialBtn(context, 'WhatsApp', Icons.chat_bubble_outline_rounded, Colors.green),
        _socialBtn(context, 'Instagram', Icons.camera_alt_outlined, Colors.purple),
        _socialBtn(context, 'Facebook', Icons.facebook_outlined, Colors.blue),
        _socialBtn(context, 'SMS', Icons.sms_outlined, Colors.orange),
      ],
    );
  }

  Widget _socialBtn(BuildContext context, String label, IconData icon, Color color) {
    return SizedBox(
      width: 65,
      child: Column(
        children: [
          InkWell(
            onTap: controller.shareReferral,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 60, width: 60,
              decoration: BoxDecoration(
                color: color.withOpacityX(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withOpacityX(0.2)),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
          ),
          const SizedBox(height: 8),
          Text(label,  maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,style: context.textStyle.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStepItem(BuildContext context, int step, Map<String, String> data) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44, width: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [context.colorScheme.primary, Colors.blueAccent]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: Text('$step', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['title']!, style: context.textStyle.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(data['desc']!, style: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline, height: 1.5, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEligibilityNote(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.customColors.info.withOpacityX(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.customColors.info.withOpacityX(0.1)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: context.customColors.info, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'To earn rewards, your friends must complete their first successful 20L jar order.',
              style: TextStyle(fontSize: 12, color: context.customColors.info, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [BoxShadow(color: Colors.black.withOpacityX(0.08), blurRadius: 20, offset: const Offset(0, -10))],
      ),
      child: RoundedButton(
        text: 'INVITE YOUR FRIENDS NOW',
        onPressed: controller.shareReferral,
        width: double.infinity,
      ),
    );
  }
}

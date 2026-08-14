/// @Created by Adarsh Tiwari on 6/27/2026
/// Refactored for full responsiveness and adaptive scaling.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/extensions.dart';
import 'data/model/subscription_plan_model.dart';
import 'subscription_controller.dart';

const Color _blue = Color(0xff1565C0);

class WaterSubscriptionScreen extends StatelessWidget {
  const WaterSubscriptionScreen({super.key});


  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SubscriptionController>()) {
      Get.put(SubscriptionController());
    }
    final ctrl = SubscriptionController.to;

    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "WaterKart Plans",
          style: context.textStyle.titleMedium?.copyWith(color: context.colorScheme.primary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.colorScheme.onSurface, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (ctrl.isLoadingPlans.value) {
            return const Center(child: CircularProgressIndicator());
          }
        
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBanner(context),
                    const SizedBox(height: 20),
                    _buildProductCard(context),
                    const SizedBox(height: 24),
                    _buildDeliveryPreferences(context, ctrl),
                    const SizedBox(height: 32),
                    Text(
                      "Choose Your Plan",
                      style: context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
        
                    // ── Dynamic plan cards ──────────────────
                    ...ctrl.plans.asMap().entries.map((entry) {
                      final plan = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Obx(
                          () => _PlanCard(
                            plan: plan,
                            isSelected: ctrl.selectedPlan.value?.id == plan.id,
                            onTap: () => ctrl.selectPlan(plan),
                          ),
                        ),
                      );
                    }),
        
                    const SizedBox(height: 16),
                    _buildBillingSummary(context, ctrl),
                    const SizedBox(height: 32),
                    _buildSubscribeButton(context, ctrl),
                    const SizedBox(height: 16),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shield_outlined, size: 14, color: context.colorScheme.outline),
                          const SizedBox(width: 6),
                          Text(
                            "Cancel or modify anytime.",
                            style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [
            context.colorScheme.primary.withOpacityX(0.1),
            context.colorScheme.surfaceContainerLowest,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Subscription\nPlans",
                  style: context.textStyle.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: context.colorScheme.primary,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Never run out of water. Get scheduled deliveries at discounted prices.",
                  style: context.textStyle.bodySmall?.copyWith(color: context.colorScheme.outline, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.water_drop_rounded, size: context.isTabletDevice ? 100 : 70, color: context.colorScheme.primary),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: context.colorScheme.shadow.withOpacityX(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: context.colorScheme.primary.withOpacityX(0.1), shape: BoxShape.circle),
                child: Icon(Icons.opacity, color: context.colorScheme.primary, size: 24),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "20L Drinking Water Can",
                      style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text("Regular Price: ₹80/Can", style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline)),
                  ],
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: context.colorScheme.primary.withOpacityX(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(
              "Save up to 25%",
              style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ── Delivery Preferences ───────────────────────────────────────────────
  Widget _buildDeliveryPreferences(BuildContext context, SubscriptionController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Delivery Preferences",
          style: context.textStyle.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 400;
            return Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                // Frequency
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: isNarrow ? constraints.maxWidth : 250),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Frequency", style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Obx(() => Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ["Daily", "Alternate", "Weekly"].map((freq) {
                          final isSelected = ctrl.selectedFrequency.value == freq;
                          return GestureDetector(
                            onTap: () => ctrl.selectFrequency(freq),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected ? context.colorScheme.primary : context.colorScheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isSelected ? Colors.transparent : context.colorScheme.outlineVariant.withOpacityX(0.5)),
                              ),
                              child: Text(
                                freq,
                                style: TextStyle(
                                  color: isSelected ? context.colorScheme.onPrimary : context.colorScheme.onSurface,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      )),
                    ],
                  ),
                ),
                // Quantity
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: isNarrow ? constraints.maxWidth : 200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Quantity per delivery", style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Obx(() => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _qtyActionBtn(Icons.remove, ctrl.decrement, color: context.colorScheme.surfaceContainerHigh, iconColor: context.colorScheme.onSurface),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('${ctrl.quantity.value}', style: context.textStyle.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                          ),
                          _qtyActionBtn(Icons.add, ctrl.increment, color: context.colorScheme.primary, iconColor: context.colorScheme.onPrimary),
                          const SizedBox(width: 12),
                          Text("Cans", style: context.textStyle.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: context.colorScheme.outline)),
                        ],
                      )),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _qtyActionBtn(IconData icon, VoidCallback onTap, {required Color color, required Color iconColor}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: iconColor),
      ),
    );
  }

  // ── Billing Summary ────────────────────────────────────────────────────
  Widget _buildBillingSummary(BuildContext context, SubscriptionController ctrl) {
    return Obx(() {
      final plan = ctrl.selectedPlan.value;
      if (plan == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
          boxShadow: [BoxShadow(color: context.colorScheme.shadow.withOpacityX(0.02), blurRadius: 10)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Billing Summary", style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _summaryRow("Plan Duration", "${plan.durationMonths} Months", context: context),
            const SizedBox(height: 12),
            _summaryRow("Regular Price", "₹${ctrl.regularTotal.round()}", context: context),
            const SizedBox(height: 12),
            _summaryRow("Plan Discount (${plan.discountPercent}%)", "-₹${ctrl.planDiscount.round()}", valueColor: context.customColors.success, context: context),
            const SizedBox(height: 12),
            _summaryRow("Delivery", plan.discountPercent >= 12 ? "Free" : "₹50", valueColor: plan.discountPercent >= 12 ? context.customColors.success : null, context: context),
            const Divider(height: 32),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Total Amount",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  "₹${ctrl.grandTotal.round()}",
                  style: TextStyle(
                    color: context.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.customColors.success.withOpacityX(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: context.customColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "You Save ₹${ctrl.annualSavings.round()} Per Year",
                      style: TextStyle(
                        color: context.customColors.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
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

  Widget _summaryRow(String label, String value, {Color? valueColor, required BuildContext context}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: context.colorScheme.outline, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: valueColor ?? context.colorScheme.onSurface, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ── Subscribe Button ───────────────────────────────────────────────────
  Widget _buildSubscribeButton(BuildContext context, SubscriptionController ctrl) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: ctrl.isSubmitting.value ? null : () => ctrl.subscribe(),
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colorScheme.primary,
          foregroundColor: context.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          shadowColor: context.colorScheme.primary.withOpacityX(0.4),
        ),
        child: ctrl.isSubmitting.value
            ? CircularProgressIndicator(color: context.colorScheme.onPrimary)
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Confirm & Subscribe", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
      ),
    ));
  }
}

// ── Plan Card Widget ────────────────────────────────────────────────────────
class _PlanCard extends StatelessWidget {
  final SubscriptionPlanModel plan;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlanCard({required this.plan, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? context.colorScheme.primary : context.colorScheme.outlineVariant.withOpacityX(0.5), width: isSelected ? 2 : 1),
              boxShadow: [BoxShadow(color: context.colorScheme.shadow.withOpacityX(isSelected ? .06 : .02), blurRadius: 10)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(plan.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                          _badge(plan.saveLabel, context.customColors.success.withOpacityX(0.1), context.customColors.success),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(plan.subtitle, style: TextStyle(fontSize: 12, color: context.colorScheme.outline, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          Text(plan.formattedPrice, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.colorScheme.primary)),
                          Text(plan.formattedOriginalPrice, style: TextStyle(decoration: TextDecoration.lineThrough, color: context.colorScheme.outline, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _PlanStatusIndicator(isSelected: isSelected, context: context),
              ],
            ),
          ),
          if (plan.isPopular)
            Positioned(
              top: -10,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: context.colorScheme.primary, borderRadius: BorderRadius.circular(10)),
                child: Text("BEST VALUE", style: TextStyle(color: context.colorScheme.onPrimary, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class _PlanStatusIndicator extends StatelessWidget {
  final bool isSelected;
  final BuildContext context;
  const _PlanStatusIndicator({required this.isSelected, required this.context});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isSelected ? this.context.colorScheme.primary : this.context.colorScheme.outlineVariant, width: 2),
        color: isSelected ? this.context.colorScheme.primary : Colors.transparent,
      ),
      child: isSelected ? Icon(Icons.check, color: this.context.colorScheme.onPrimary, size: 14) : null,
    );
  }
}

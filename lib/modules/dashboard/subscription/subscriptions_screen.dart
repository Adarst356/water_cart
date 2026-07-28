/// @Created by Adarsh Tiwari on 6/27/2026
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'data/model/subscription_plan_model.dart';
import 'subscription_controller.dart';

class WaterSubscriptionScreen extends StatelessWidget {
  const WaterSubscriptionScreen({super.key});

  static const Color _blue = Color(0xff1565C0);

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SubscriptionController>()) {
      Get.put(SubscriptionController());
    }
    final ctrl = SubscriptionController.to;

    return Scaffold(
      backgroundColor: const Color(0xffF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "WaterKart",
          style: TextStyle(color: _blue, fontWeight: FontWeight.bold),
        ),
        leading: const BackButton(color: Colors.black),
      ),
      body: Obx(() {
        if (ctrl.isLoadingPlans.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBanner(),
              const SizedBox(height: 16),
              _buildProductCard(),
              const SizedBox(height: 20),
              _buildDeliveryPreferences(ctrl),
              const SizedBox(height: 24),
              const Text(
                "Choose a Plan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // ── Dynamic plan cards from Supabase ──────────────────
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

              const SizedBox(height: 8),
              _buildBillingSummary(ctrl),
              const SizedBox(height: 24),
              _buildSubscribeButton(ctrl),
              const SizedBox(height: 12),
              const Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 14, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      "Cancel or modify subscription anytime.",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  // ── Banner ─────────────────────────────────────────────────────────────
  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xffE3F2FD), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Water Subscription\nPlans",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff0D47A1),
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Never run out of drinking water.\nGet scheduled deliveries at\ndiscounted prices.",
                  style: TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.water_drop, size: 80, color: _blue),
        ],
      ),
    );
  }

  // ── Product Card ───────────────────────────────────────────────────────
  Widget _buildProductCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: Color(0xffE3F2FD),
            child: Icon(Icons.opacity, color: _blue),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "20L Drinking Water Can",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 2),
                Text("₹80/Can",
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xffE8F0FE),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "Subscribe and save",
              style: TextStyle(
                  color: _blue, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── Delivery Preferences ───────────────────────────────────────────────
  Widget _buildDeliveryPreferences(SubscriptionController ctrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Delivery Preferences",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Frequency
            Expanded(
              flex: 11,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Frequency",
                      style:
                      TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Obx(
                        () => Wrap(
                      spacing: 4,
                      runSpacing: 6,
                      children: ["Daily", "Alternate Days", "Weekly"]
                          .map((freq) {
                        final isSelected =
                            ctrl.selectedFrequency.value == freq;
                        return GestureDetector(
                          onTap: () => ctrl.selectFrequency(freq),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color:
                              isSelected ? _blue : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              freq,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black45,
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Quantity
            Expanded(
              flex: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text("Quantity per delivery",
                      style:
                      TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Obx(
                        () => Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: ctrl.decrement,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.remove, size: 16),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8),
                          child: Text(
                            '${ctrl.quantity.value}',
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        GestureDetector(
                          onTap: ctrl.increment,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _blue,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.add,
                                size: 16, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text("Cans",
                            style: TextStyle(
                                fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "₹80/Can (Regular)",
                    style: TextStyle(
                        color: _blue,
                        fontSize: 11,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Billing Summary ────────────────────────────────────────────────────
  Widget _buildBillingSummary(SubscriptionController ctrl) {
    return Obx(() {
      final plan = ctrl.selectedPlan.value;
      if (plan == null) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Billing Summary (${plan.title})",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
            _summaryRow(
              "Regular Price (${ctrl.quantity.value} Cans/${ctrl.selectedFrequency.value})",
              "₹${ctrl.regularTotal.round()}",
            ),
            const SizedBox(height: 8),
            _summaryRow(
              "Plan Discount (${plan.discountPercent}%)",
              "-₹${ctrl.planDiscount.round()}",
              valueColor: Colors.green,
            ),
            const SizedBox(height: 8),
            _summaryRow(
              "Delivery Charges",
              plan.discountPercent >= 12 ? "Free" : "₹50",
              valueColor: plan.discountPercent >= 12 ? Colors.green : null,
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, thickness: 1, color: Colors.black12),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Total",
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  "₹${ctrl.grandTotal.round()}",
                  style: const TextStyle(
                    color: _blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xffE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer_outlined,
                      color: Colors.green, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    "You Save ₹${ctrl.annualSavings.round()} Per Year",
                    style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(color: Colors.black54, fontSize: 13)),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: valueColor ?? Colors.black87,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ── Subscribe Button ───────────────────────────────────────────────────
  Widget _buildSubscribeButton(SubscriptionController ctrl) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: ctrl.isSubmitting.value
            ? null
            : () => ctrl.subscribe(),
        style: ElevatedButton.styleFrom(
          backgroundColor: _blue,
          disabledBackgroundColor: _blue.withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: ctrl.isSubmitting.value
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Subscribe Now",
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward,
                color: Colors.white, size: 18),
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

  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon => switch (plan.durationMonths) {
    1 => Icons.calendar_today_outlined,
    3 => Icons.star_outline,
    6 => Icons.emoji_events_outlined,
    _ => Icons.diamond_outlined,
  };

  Color get _iconBg => switch (plan.durationMonths) {
    6 => const Color(0xffE8F5E9),
    12 => const Color(0xffF3E5F5),
    _ => const Color(0xffEBF3FF),
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? const Color(0xff1565C0)
                    : Colors.grey.shade200,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: _iconBg,
                  child: Icon(_icon,
                      color: const Color(0xff1565C0), size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title + price
                      Expanded(
                        flex: 11,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    plan.title,
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffE8F5E9),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    plan.saveLabel,
                                    style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            Text(plan.subtitle,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  plan.formattedPrice,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  plan.formattedOriginalPrice,
                                  style: const TextStyle(
                                    decoration:
                                    TextDecoration.lineThrough,
                                    color: Colors.grey,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Features
                      Expanded(
                        flex: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: plan.features.map((feat) {
                            return Padding(
                              padding:
                              const EdgeInsets.symmetric(vertical: 1),
                              child: Row(
                                children: [
                                  const Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.grey,
                                      size: 11),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      feat,
                                      style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.black38),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isSelected
                      ? const Color(0xff1565C0)
                      : Colors.grey,
                  size: 18,
                ),
              ],
            ),
          ),

          // Popular badge
          if (plan.isPopular)
            Positioned(
              top: -9,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xff0D47A1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  "MOST POPULAR",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
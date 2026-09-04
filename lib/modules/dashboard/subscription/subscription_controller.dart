import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/theme_extensions.dart';
import 'data/model/subscription_model.dart';
import 'data/model/subscription_plan_model.dart';

/// @Created by Adarsh Tiwari on 6/27/2026
class SubscriptionController extends GetxController {
  static SubscriptionController get to => Get.find();

  final _db = Supabase.instance.client;

  // ── State ─────────────────────────────────────────────────────────────
  final RxList<SubscriptionPlanModel> plans = <SubscriptionPlanModel>[].obs;
  final RxBool isLoadingPlans = false.obs;
  final RxBool isSubmitting = false.obs;

  // ── User selections ───────────────────────────────────────────────────
  final Rx<SubscriptionPlanModel?> selectedPlan = Rx(null);
  final RxString selectedFrequency = 'Daily'.obs;
  final RxInt quantity = 1.obs;

  // Price per can (could come from product model later)
  static const double pricePerCan = 80.0;

  @override
  void onInit() {
    super.onInit();
    fetchPlans();
  }

  // ── Fetch Plans from Supabase ─────────────────────────────────────────
  Future<void> fetchPlans() async {
    isLoadingPlans.value = true;
    try {
      final res = await _db
          .from('subscription_plans')
          .select()
          .eq('is_active', true)
          .order('duration_months');

      plans.assignAll(
        (res as List).map((e) => SubscriptionPlanModel.fromJson(e)).toList(),
      );

      // Auto-select popular plan
      selectedPlan.value =
          plans.firstWhereOrNull((p) => p.isPopular) ?? plans.firstOrNull;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load plans: $e');
    } finally {
      isLoadingPlans.value = false;
    }
  }

  void selectPlan(SubscriptionPlanModel plan) => selectedPlan.value = plan;
  void selectFrequency(String freq) => selectedFrequency.value = freq;

  void increment() {
    if (quantity.value < 10) quantity.value++;
  }

  void decrement() {
    if (quantity.value > 1) quantity.value--;
  }

  // ── Computed billing values ───────────────────────────────────────────
  /// Days per month based on frequency
  int get _daysPerMonth => switch (selectedFrequency.value) {
    'Daily' => 30,
    'Alternate Days' => 15,
    'Weekly' => 4,
    _ => 30,
  };

  int get totalCans {
    final plan = selectedPlan.value;
    if (plan == null) return 0;
    return quantity.value * _daysPerMonth * plan.durationMonths;
  }

  double get regularTotal => totalCans * pricePerCan;

  double get planDiscount {
    final plan = selectedPlan.value;
    if (plan == null) return 0;
    return regularTotal * plan.discountPercent / 100;
  }

  double get grandTotal => regularTotal - planDiscount;

  double get annualSavings {
    final plan = selectedPlan.value;
    if (plan == null) return 0;
    final monthsInYear = 12 / plan.durationMonths;
    return planDiscount * monthsInYear;
  }

  // ── Subscribe ─────────────────────────────────────────────────────────
  Future<void> subscribe({String? addressId}) async {
    final plan = selectedPlan.value;
    if (plan == null) return;

    isSubmitting.value = true;
    try {
      final now = DateTime.now();
      final endDate = DateTime(
        now.year,
        now.month + plan.durationMonths,
        now.day,
      );

      final model = SubscriptionModel(
        planId: plan.id,
        addressId: addressId,
        frequency: selectedFrequency.value,
        quantityPerDelivery: quantity.value,
        startDate: now,
        endDate: endDate,
        totalAmount: grandTotal,
      );

      final data = model.toInsertJson();
      data['user_id'] = _db.auth.currentUser!.id;

      await _db.from('subscriptions').insert(data);

      Get.snackbar(
        '🎉 Subscribed!',
        'Your ${plan.title} plan is now active.',
        backgroundColor: Get.context?.customColors.success ?? Colors.green,
        colorText: Get.context?.customColors.onSuccess ?? Colors.white,
        duration: const Duration(seconds: 3),
      );

      // TODO: Navigate to subscription success screen
    } catch (e) {
      Get.snackbar('Error', 'Subscription failed: $e');
    } finally {
      isSubmitting.value = false;
    }
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportScreenController extends GetxController {
  static SupportScreenController get to => Get.find();

  final RxInt expandedFaqIndex = (-1).obs;
  final subjectController = TextEditingController();
  final messageController = TextEditingController();
  final RxBool isSubmitting = false.obs;

  final List<Map<String, String>> faqs = [
    {
      'question': 'How do I pause or resume my water subscription?',
      'answer': 'Go to Profile > Subscription Plans > Active Subscription and tap "Pause Subscription". You can select pause dates and resume anytime without extra charges.'
    },
    {
      'question': 'What if my water jar delivery is delayed?',
      'answer': 'Our 24/7 support team automatically tracks delays. If delivery is delayed by more than 30 minutes past your slot, tap "Track Order" or call our 24/7 helpline.'
    },
    {
      'question': 'Can I change my delivery time slot or frequency?',
      'answer': 'Yes! You can change your 4-hour delivery slot or switch between Daily and Alternate Days directly from your active subscription settings.'
    },
    {
      'question': 'How is water quality and hygiene ensured?',
      'answer': 'All water cans undergo a 14-step automated purification and multi-stage seal test before dispatch. We only partner with certified, licensed suppliers.'
    },
    {
      'question': 'What payment methods are supported for subscriptions?',
      'answer': 'We support UPI (GPay, PhonePe, Paytm), Credit/Debit Cards, NetBanking, WaterKart Wallet, and Cash on Delivery.'
    },
  ];

  void toggleFaq(int index) {
    if (expandedFaqIndex.value == index) {
      expandedFaqIndex.value = -1;
    } else {
      expandedFaqIndex.value = index;
    }
  }

  Future<void> submitIssue() async {
    if (subjectController.text.trim().isEmpty || messageController.text.trim().isEmpty) {
      Get.snackbar(
        'Missing Information',
        'Please fill in both subject and message to submit your request',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;
    await Future.delayed(const Duration(seconds: 1));
    isSubmitting.value = false;

    subjectController.clear();
    messageController.clear();

    Get.snackbar(
      'Ticket Submitted! 💬',
      'Our 24/7 support agent will respond to your registered email shortly.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 4),
    );
  }
}
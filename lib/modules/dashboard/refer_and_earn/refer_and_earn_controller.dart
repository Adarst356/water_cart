import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class ReferAndEarnController extends GetxController {
  final referralCode = "WATER100".obs;
  
  // Stats
  final totalEarned = 400.obs;
  final pendingReferrals = 2.obs;
  final successfulReferrals = 4.obs;

  final steps = [
    {
      "title": "Invite Friends",
      "desc": "Share your code with friends who haven't tried Water Kart yet.",
      "icon": "assets/json/share_anim.json",
    },
    {
      "title": "Friend Orders",
      "desc": "They get ₹50 off on their very first 20L water jar order.",
      "icon": "assets/json/signup_anim.json",
    },
    {
      "title": "Get Reward",
      "desc": "₹100 is credited to your wallet once they receive their order.",
      "icon": "assets/json/reward_anim.json",
    }
  ];

  void copyCode() {
    Clipboard.setData(ClipboardData(text: referralCode.value));
    Get.snackbar(
      "Copied! 📋",
      "Referral code copied to clipboard",
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void shareReferral() {
    SharePlus.instance.share(
      ShareParams(
        text: "Hey! Join Water Kart for pure and instant water delivery. Use my code ${referralCode.value} and get ₹50 off on your first order! Download now: https://waterkart.app",
      ),
    );
  }

  void shareWhatsApp() {
    shareReferral();
  }
}

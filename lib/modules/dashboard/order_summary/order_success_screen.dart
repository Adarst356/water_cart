import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/rounded_button.dart';
import '../../../route/app_routes.dart';
import '../dashboard_controller.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Lottie.asset(
                'assets/json/success.json',
                width: 200,
                height: 200,
                repeat: false,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.check_circle_outline_rounded, size: 120, color: context.colorScheme.primary);
                },
              ),
              const SizedBox(height: 32),
              Text(
                'Order Placed Successfully!',
                textAlign: TextAlign.center,
                style: context.textStyle.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'Your order has been received and is being processed. You can track your delivery in the orders section.',
                textAlign: TextAlign.center,
                style: context.textStyle.bodyMedium?.copyWith(color: context.colorScheme.outline),
              ),
              const Spacer(),
              RoundedButton(
                text: 'Track Order',
                onPressed: () {
                  Get.find<DashboardController>().changeTab(3); // Assuming index 3 is Profile where orders might be
                  Get.offAllNamed(AppRoutes.dashboard);
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Get.offAllNamed(AppRoutes.dashboard),
                child: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

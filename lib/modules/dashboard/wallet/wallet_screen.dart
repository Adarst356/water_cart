import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/extensions.dart';

/// @Created by Adarsh Tiwari on 6/18/2026
/// Refactored for full responsiveness and adaptive scaling.

class WalletPaymentScreen extends StatelessWidget {
  const WalletPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Wallet & Payments",
          style: context.textStyle.titleMedium?.copyWith(
            color: context.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 1. Premium Wallet Balance Card
                  _buildWalletCard(context),
        
                  const SizedBox(height: 32),
        
                  /// 2. Quick Add Money Section
                  Text(
                    "Quick Top-up Wallet",
                    style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: ["+ ₹200", "+ ₹500", "+ ₹1,000", "+ ₹2,000"].map((amount) {
                      return OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: context.colorScheme.primary),
                          backgroundColor: context.colorScheme.surfaceContainerLowest,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        child: Text(
                          amount,
                          style: TextStyle(color: context.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      );
                    }).toList(),
                  ),
        
                  const SizedBox(height: 32),
        
                  /// 3. Saved Payment Methods Section
                  Text(
                    "Saved Payment Methods",
                    style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
        
                  _buildPaymentMethodTile(
                    context,
                    icon: Icons.account_balance_rounded,
                    title: "Google Pay / UPI ID",
                    subtitle: "adarsh@okaxis",
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentMethodTile(
                    context,
                    icon: Icons.credit_card_rounded,
                    title: "HDFC Bank Debit Card",
                    subtitle: "•••• •••• •••• 4321",
                  ),
        
                  const SizedBox(height: 32),
        
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Recent Transactions",
                          style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 16),
                      TextButton(
                        onPressed: () {},
                        child: Text("View All", style: TextStyle(color: context.colorScheme.primary, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
        
                  _buildTransactionTile(
                    context,
                    title: "3 Months Subscription Plan",
                    date: "18 June 2026 • 11:30 AM",
                    amount: "- ₹6,300",
                    isCredit: false,
                  ),
                  const SizedBox(height: 12),
                  _buildTransactionTile(
                    context,
                    title: "Wallet Top-up Added",
                    date: "15 June 2026 • 04:15 PM",
                    amount: "+ ₹2,000",
                    isCredit: true,
                  ),
                  const SizedBox(height: 12),
                  _buildTransactionTile(
                    context,
                    title: "Cashback Reward Received",
                    date: "11 June 2026 • 09:00 AM",
                    amount: "+ ₹50",
                    isCredit: true,
                  ),
        
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          colors: [context.colorScheme.primary, context.colorScheme.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.primary.withOpacityX(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "WaterKart Wallet Balance",
                  style: TextStyle(color: context.colorScheme.onPrimary.withOpacityX(0.7), fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.account_balance_wallet_outlined, color: context.colorScheme.onPrimary, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "₹1,250.50",
              style: context.textStyle.headlineLarge?.copyWith(
                color: context.colorScheme.onPrimary,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colorScheme.onPrimary.withOpacityX(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_user_rounded, color: context.colorScheme.onPrimary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Fastest checkout! Safe & secured by bank-grade encryption.",
                    style: TextStyle(color: context.colorScheme.onPrimary, fontSize: 11, height: 1.4),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.colorScheme.primary.withOpacityX(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: context.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: context.colorScheme.outline, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.colorScheme.outline, size: 20),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(BuildContext context, {
    required String title,
    required String date,
    required String amount,
    required bool isCredit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCredit 
                  ? context.customColors.success.withOpacityX(0.1) 
                  : context.colorScheme.error.withOpacityX(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.add_rounded : Icons.remove_rounded,
              color: isCredit ? context.customColors.success : context.colorScheme.error,
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textStyle.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(color: context.colorScheme.outline, fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            amount,
            style: TextStyle(
              color: isCredit ? context.customColors.success : context.colorScheme.onSurface,
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

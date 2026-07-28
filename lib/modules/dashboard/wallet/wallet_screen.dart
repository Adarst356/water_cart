import 'package:flutter/material.dart';

/// @Created by Adarsh Tiwari on 6/18/2026
class WalletPaymentScreen extends StatelessWidget {
  const WalletPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Wallet & Payments",
          style: TextStyle(
            color: Color(0xff1565C0),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 1. Premium Wallet Balance Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xff0D47A1), Color(0xff1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xff1565C0).withOpacity(.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "WaterKart Wallet Balance",
                        style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      Icon(Icons.account_balance_wallet_outlined, color: Colors.white, size: 24),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "₹1,250.50",
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Fastest checkout! Safe & secured by banking standards.",
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// 2. Quick Add Money Section
            const Text(
              "Quick Top-up Wallet",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["+ ₹200", "+ ₹500", "+ ₹1,000", "+ ₹2,000"].map((amount) {
                return OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xff1565C0)),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  child: Text(
                    amount,
                    style: const TextStyle(color: Color(0xff1565C0), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            /// 3. Saved Payment Methods Section
            const Text(
              "Saved Payment Methods",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _buildPaymentMethodTile(
              icon: Icons.account_balance,
              title: "Google Pay / UPI ID",
              subtitle: "adarsh@okaxis",
              isUpi: true,
            ),
            const SizedBox(height: 10),
            _buildPaymentMethodTile(
              icon: Icons.credit_card,
              title: "HDFC Bank Debit Card",
              subtitle: "•••• •••• •••• 4321",
              isUpi: false,
            ),

            const SizedBox(height: 24),

            /// 4. Recent Transactions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Transactions",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text("View All", style: TextStyle(color: Color(0xff1565C0), fontWeight: FontWeight.w600)),
                )
              ],
            ),

            _buildTransactionTile(
              title: "3 Months Subscription Plan",
              date: "18 June 2026 • 11:30 AM",
              amount: "- ₹6,300",
              isCredit: false,
              status: "Success",
            ),
            const SizedBox(height: 10),
            _buildTransactionTile(
              title: "Wallet Top-up Added",
              date: "15 June 2026 • 04:15 PM",
              amount: "+ ₹2,000",
              isCredit: true,
              status: "Success",
            ),
            const SizedBox(height: 10),
            _buildTransactionTile(
              title: "Cashback Reward Received",
              date: "11 June 2026 • 09:00 AM",
              amount: "+ ₹50",
              isCredit: true,
              status: "Success",
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// Payment Method Tile Helper (Responsive Layout)
  Widget _buildPaymentMethodTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isUpi,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xffEBF3FF),
            child: Icon(icon, color: const Color(0xff1565C0), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
        ],
      ),
    );
  }

  /// Transaction History Tile Helper (Responsive Layout)
  Widget _buildTransactionTile({
    required String title,
    required String date,
    required String amount,
    required bool isCredit,
    required String status,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          // Dynamic Transaction Icon Background
          CircleAvatar(
            radius: 18,
            backgroundColor: isCredit ? Colors.green.shade50 : Colors.red.shade50,
            child: Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              color: isCredit ? Colors.green : Colors.red,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),

          // Transaction Title & Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Amount Text
          Text(
            amount,
            style: TextStyle(
              color: isCredit ? Colors.green.shade700 : Colors.black45,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
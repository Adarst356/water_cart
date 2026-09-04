import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/rounded_button.dart';
import 'support_screen_controller.dart';

class SupportScreen extends GetView<SupportScreenController> {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        title: const Text('24/7 Help & Support', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLiveSupportHeader(context),
              const SizedBox(height: 20),
              _buildContactOptionsGrid(context),
              const SizedBox(height: 24),
              _buildFaqSection(context),
              const SizedBox(height: 24),
              _buildReportIssueForm(context),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveSupportHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.colorScheme.primary,
            context.colorScheme.primary.withOpacityX(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.primary.withOpacityX(0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacityX(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Colors.greenAccent, size: 10),
                    SizedBox(width: 6),
                    Text(
                      'ONLINE 24/7',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(Icons.headset_mic_rounded, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'We are here to help you 24/7',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Get instant assistance with orders, subscriptions, water quality, and payments anytime.',
            style: TextStyle(
              color: Colors.white.withOpacityX(0.9),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactOptionsGrid(BuildContext context) {
    final contacts = [
      {
        'title': 'Call Support',
        'subtitle': '1800-123-WATER',
        'icon': Icons.phone_in_talk_rounded,
        'color': context.colorScheme.primary,
        'onTap': () => Get.snackbar('Calling Helpline', 'Dialing 1800-123-WATER (24/7 Toll Free)'),
      },
      {
        'title': 'WhatsApp Chat',
        'subtitle': '+91 98765 43210',
        'icon': Icons.chat_rounded,
        'color': const Color(0xFF25D366),
        'onTap': () => Get.snackbar('WhatsApp Support', 'Opening WhatsApp chat with customer care...'),
      },
      {
        'title': 'Email Support',
        'subtitle': 'support@waterkart.com',
        'icon': Icons.email_rounded,
        'color': context.colorScheme.secondary,
        'onTap': () => Get.snackbar('Email Us', 'Opening mail client to support@waterkart.com'),
      },
      {
        'title': 'Live Agent',
        'subtitle': 'Avg response < 2m',
        'icon': Icons.support_agent_rounded,
        'color': context.customColors.info,
        'onTap': () => Get.snackbar('Live Chat', 'Connecting with an available support representative...'),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: contacts.length,
      itemBuilder: (context, index) {
        final item = contacts[index];
        final Color color = item['color'] as Color;
        return InkWell(
          onTap: item['onTap'] as VoidCallback,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.4)),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacityX(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacityX(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item['icon'] as IconData, color: color, size: 20),
                ),
                const SizedBox(height: 10),
                Text(
                  item['title'] as String,
                  style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item['subtitle'] as String,
                  style: context.textStyle.labelSmall?.copyWith(color: context.colorScheme.outline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFaqSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Frequently Asked Questions',
          style: context.textStyle.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: controller.faqs.asMap().entries.map((entry) {
              final idx = entry.key;
              final faq = entry.value;
              final isExpanded = controller.expandedFaqIndex.value == idx;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isExpanded ? context.colorScheme.primary : context.colorScheme.outlineVariant.withOpacityX(0.5),
                  ),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    key: Key('faq_$idx'),
                    initiallyExpanded: isExpanded,
                    onExpansionChanged: (_) => controller.toggleFaq(idx),
                    leading: Icon(
                      Icons.help_outline_rounded,
                      color: isExpanded ? context.colorScheme.primary : context.colorScheme.outline,
                    ),
                    title: Text(
                      faq['question']!,
                      style: context.textStyle.bodyMedium?.copyWith(
                        fontWeight: isExpanded ? FontWeight.bold : FontWeight.w600,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Text(
                          faq['answer']!,
                          style: context.textStyle.bodySmall?.copyWith(
                            color: context.colorScheme.outline,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReportIssueForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colorScheme.outlineVariant.withOpacityX(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rate_review_outlined, color: context.colorScheme.primary),
              const SizedBox(width: 10),
              Text(
                'Report an Issue / Feedback',
                style: context.textStyle.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller.subjectController,
            decoration: InputDecoration(
              hintText: 'Issue Subject (e.g. Delivery Delay, Jar Leak)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller.messageController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Describe your issue in detail...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Obx(
            () => RoundedButton(
              text: controller.isSubmitting.value ? 'Submitting...' : 'Submit Request',
              onPressed: controller.isSubmitting.value ? () {} : () => controller.submitIssue(),
            ),
          ),
        ],
      ),
    );
  }
}
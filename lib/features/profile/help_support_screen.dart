import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  final List<Map<String, String>> _faqs = const [
    {
      "q": "How do I list my property for free on Propertywala?",
      "a": "Tap the 'Sell' button on the bottom bar, select whether you are an Owner, Agent, Builder or Banker, choose your property type (Flat, House, Plot, Farm, etc.), enter area & price, and upload up to 4 photos."
    },
    {
      "q": "How does Bank Auction work for properties, cars and bikes?",
      "a": "Bank auctions feature seized distressed assets (Flats, Villas, Commercial, Cars, and Bikes) under loan recovery & SARFAESI. You can view reserve prices, download auction notices, and schedule yard inspections."
    },
    {
      "q": "What is Propertywala PRO membership?",
      "a": "PRO plans start at ₹ 48 (Starter - 3 contacts) and ₹ 499 (Standard Pro - 40 contacts) with 5x visibility boost for your posted properties."
    },
    {
      "q": "How do verified service providers work?",
      "a": "We connect you directly with 4 verified expert categories: Interior & Vastu, Legal Title Verification, Lawyer / Advocate, and Banker for Home Loans. Service providers can also register their firm directly in the app."
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Help & Customer Support"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(size.width * 0.04),
          children: [
            // Default Official Support Cards (Contact Details Only)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: "+91 98765 00000"));
                      ToastService.success("Helpline number copied: +91 98765 00000", context: context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: const [
                          Icon(Icons.headset_mic_outlined, color: AppColors.primary, size: 28),
                          SizedBox(height: 6),
                          Text("Helpline Support", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text("+91 98765 00000", style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Clipboard.setData(const ClipboardData(text: "support@propertywala.com"));
                      ToastService.success("Official email copied: support@propertywala.com", context: context);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: const [
                          Icon(Icons.mark_email_read_outlined, color: AppColors.primary, size: 28),
                          SizedBox(height: 6),
                          Text("Official Email", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text("support@propertywala.com", style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: size.height * 0.03),

            SectionHeader(title: "Frequently Asked Questions"),
            SizedBox(height: size.height * 0.01),

            ..._faqs.map((faq) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ExpansionTile(
                    shape: const Border(),
                    title: Text(
                      faq["q"]!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                        child: Text(
                          faq["a"]!,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                        ),
                      )
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

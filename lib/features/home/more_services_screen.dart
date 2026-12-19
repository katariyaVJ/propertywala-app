import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/services/home_loan_screen.dart';
import 'package:propertywala_app/features/services/service_professionals_screen.dart';
import 'package:propertywala_app/features/services/service_provider_register_screen.dart';

class MoreServicesScreen extends StatelessWidget {
  const MoreServicesScreen({super.key});

  final List<Map<String, dynamic>> _services = const [
    {
      "title": "Interior & Vastu",
      "subtitle": "Turnkey interior designers, 3D modular plans & scientific vastu audits.",
      "icon": Icons.architecture_rounded,
      "color": Colors.teal,
      "tag": "Interior & Vastu",
      "categoryKey": "Interior & Vastu",
      "desc": "Verified turnkey interior decorators, modular kitchen specialists & Vedic non-demolition Vastu experts.",
    },
    {
      "title": "Legal Title Verification",
      "subtitle": "30-year search reports, title clearance certificates & NA 7/12 land audits.",
      "icon": Icons.verified_user_outlined,
      "color": Colors.deepPurple,
      "tag": "Search & Title",
      "categoryKey": "Legal Title Verification",
      "desc": "Certified title investigation lawyers for 30-year search reports, non-encumbrance & agricultural to NA land verification.",
    },
    {
      "title": "Lawyer / Advocate",
      "subtitle": "High Court advocates for sale deed drafting, registry & dispute resolution.",
      "icon": Icons.gavel_rounded,
      "color": Colors.indigo,
      "tag": "Property Advocate",
      "categoryKey": "Lawyer / Advocate",
      "desc": "Experienced property lawyers for sale deed registration, power of attorney, partition deeds & court litigation.",
    },
    {
      "title": "Banker (for Loan)",
      "subtitle": "Direct authorized bank loan officers from SBI, HDFC, ICICI & BOB.",
      "icon": Icons.account_balance_outlined,
      "color": Color(0xFF0284C7),
      "tag": "Bank Loan Officer",
      "categoryKey": "Banker (for Loan)",
      "desc": "Connect directly with authorized bank loan executives for lowest ROI, instant in-principle sanction & mortgage loans.",
    },
  ];

  void _onServiceTapped(BuildContext context, Map<String, dynamic> service) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceProfessionalsScreen(
          serviceCategory: service["categoryKey"] ?? (service["title"] as String),
          serviceIcon: service["icon"] as IconData,
          categoryColor: service["color"] as Color,
          categoryDescription: service["desc"] ?? (service["subtitle"] as String),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Property Services & Hub"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "Direct Professional Services",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Verified experts for legal title check, loans, agreement & interior design.",
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Redesigned clean, large & professional cards list
            ..._services.map((service) {
              final color = service["color"] as Color;
              final icon = service["icon"] as IconData;
              final title = service["title"] as String;
              final subtitle = service["subtitle"] as String;
              final tag = service["tag"] as String;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _onServiceTapped(context, service),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              icon,
                              color: color,
                              size: 28, // Enlarged icon size
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 15, // Enlarged font size
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  subtitle,
                                  style: const TextStyle(
                                    fontSize: 12, // Enlarged and readable
                                    color: AppColors.textSecondary,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            // ─── Home Loan & EMI Calculator Quick Tool ───────────────────
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeLoanScreen()),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF0284C7).withOpacity(0.3), width: 1.5),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calculate_outlined,
                            color: Color(0xFF0284C7),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Home Loan EMI Calculator",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    "FREE TOOL",
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0284C7),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 3),
                              Text(
                                "Calculate monthly EMI, tenure & interest rates across banks.",
                                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 4),

            // ─── Register as Expert CTA Banner ─────────────────────────
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ServiceProviderRegisterScreen()),
                ),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.add_business_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Are you a Service Professional?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Tap here to list your service & get clients",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "List Service",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

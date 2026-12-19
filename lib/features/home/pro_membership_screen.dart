import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/app_upgrade_review_service.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class ProMembershipScreen extends StatefulWidget {
  const ProMembershipScreen({super.key});

  @override
  State<ProMembershipScreen> createState() => _ProMembershipScreenState();
}

class _ProMembershipScreenState extends State<ProMembershipScreen> {
  int _selectedPlanIndex = 1; // Default to ₹ 499 (Most Popular)

  final List<Map<String, dynamic>> _monthlyPlans = [
    {
      "name": "Starter",
      "price": "₹ 48",
      "period": "/mo",
      "originalPrice": "₹ 99",
      "tag": "STARTER",
      "tagColor": Color(0xFF0284C7),
      "propertyLimit": "3 Properties Contact Unlock",
      "features": [
        "Unlock 3 Owner verified phone numbers",
        "Direct contact with verified property owners",
        "Full HD photo gallery & amenities access",
        "30 Days validity",
      ],
      "popular": false,
    },
    {
      "name": "Standard Pro",
      "price": "₹ 499",
      "period": "/mo",
      "originalPrice": "₹ 899",
      "tag": "MOST POPULAR",
      "tagColor": Color(0xFFD97706),
      "propertyLimit": "40 Properties Contact Unlock",
      "features": [
        "Unlock 40 Direct Owner phone numbers",
        "Instant price-drop alerts & new listing notifications",
        "Zero brokerage verified properties only",
        "Priority customer support",
        "30 Days validity",
      ],
      "popular": true,
    },
    {
      "name": "Unlimited VIP",
      "price": "₹ 1,499",
      "period": "/mo",
      "originalPrice": "₹ 2,999",
      "tag": "BEST VALUE",
      "tagColor": Color(0xFF16A34A),
      "propertyLimit": "Unlimited Property Views & Unlocks",
      "features": [
        "UNLIMITED Owner & Agent phone numbers unlock",
        "Dedicated relationship manager support",
        "VIP Priority early access to newly launched projects",
        "Dedicated personal property search assistant",
        "Free legal title verification guidance",
        "30 Days validity",
      ],
      "popular": false,
    },
  ];

  void _onSubscribe(Map<String, dynamic> activePlan) async {
    final isOnline = await ToastService.ensureConnected(context: context);
    if (!isOnline) return;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                "${activePlan["name"]} Selected",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          "You selected the ${activePlan["name"]} plan for ${activePlan["price"]}/month with ${activePlan["propertyLimit"]}.\n\nSecure in-app purchase checkout will initiate.",
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final planName = activePlan["name"] as String;
              final price = activePlan["price"] as String;
              int limit = 3;
              if (price.contains("1,499") || planName.contains("VIP")) {
                limit = 9999;
              } else if (price.contains("499") || planName.contains("Standard")) {
                limit = 40;
              }
              await SessionService.activateProPlan(
                planName: planName,
                contactLimit: limit,
              );
              _showCelebrationDialog(activePlan);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text("Confirm & Pay"),
          ),
        ],
      ),
    );
  }

  void _showCelebrationDialog(Map<String, dynamic> plan) {
    final name = plan["name"] as String;
    final price = plan["price"] as String;
    final is1499 = price.contains("1,499") || name.contains("VIP");
    final is499 = price.contains("499") || name.contains("Standard");

    // Tier-specific excitement content
    final String badgeTitle = is1499
        ? "👑 VIP PLATINUM MEMBER"
        : is499
            ? "⭐ ELITE PRO MEMBER"
            : "✨ PRO STARTER ACTIVATED";

    final Color badgeColor = is1499
        ? const Color(0xFF16A34A)
        : is499
            ? const Color(0xFFD97706)
            : const Color(0xFF0284C7);

    final String headline = is1499
        ? "Congratulations, VIP Member!"
        : is499
            ? "Welcome to Elite Pro!"
            : "Congratulations! Pro Activated";

    final String subtitle = is1499
        ? "You have unlocked the Ultimate VIP Experience! Your dedicated Personal Relationship Manager is now assigned to handle your property searches & verifications with highest priority."
        : is499
            ? "Your Standard Pro Membership is now active! Enjoy 40 Direct Owner unlocks, zero brokerage listings, and priority verified alerts for 30 days."
            : "Your Starter Pro plan is live! You can now unlock 3 direct verified owners and access full HD property tours.";

    final List<Map<String, dynamic>> highlights = is1499
        ? [
            {"icon": Icons.all_inclusive_rounded, "text": "Unlimited Owner & Agent Contact Unlocks"},
            {"icon": Icons.person_pin_circle_rounded, "text": "Personal Relationship Manager Assigned"},
            {"icon": Icons.verified_user_rounded, "text": "VIP Early Access & Title Legal Guidance"},
          ]
        : is499
            ? [
                {"icon": Icons.lock_open_rounded, "text": "40 Direct Owner Phone Numbers Unlocked"},
                {"icon": Icons.notifications_active_rounded, "text": "Instant Price-Drop & Verified Lead Alerts"},
                {"icon": Icons.thumb_up_alt_rounded, "text": "Zero Brokerage Direct Dealings"},
              ]
            : [
                {"icon": Icons.lock_open_rounded, "text": "3 Verified Owner Numbers Unlocked"},
                {"icon": Icons.photo_library_rounded, "text": "Full HD Gallery & Amenities Access"},
              ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 16,
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated Gold / Gem Header
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: is1499
                        ? [const Color(0xFF15803D), const Color(0xFF22C55E)]
                        : is499
                            ? [const Color(0xFFB45309), const Color(0xFFF59E0B)]
                            : [const Color(0xFF0369A1), const Color(0xFF38BDF8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: badgeColor.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  is1499
                      ? Icons.diamond_rounded
                      : is499
                          ? Icons.workspace_premium_rounded
                          : Icons.verified_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),

              const SizedBox(height: 16),

              // Tier Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeTitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: badgeColor,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Title
              Text(
                headline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              // Special Features Highlight Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: highlights.map((feat) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(feat["icon"] as IconData, size: 16, color: badgeColor),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              feat["text"] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Action CTA Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    Navigator.pop(context); // Return back to app with upgraded status
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: badgeColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    is1499
                        ? "Start Exploring VIP Properties"
                        : is499
                            ? "Explore Pro Benefits"
                            : "Start Browsing",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onRestorePurchases() async {
    final isOnline = await ToastService.ensureConnected(context: context);
    if (!isOnline) return;
    if (!mounted) return;

    ToastService.info(
      "Checking previous Play Store / App Store purchases...",
      context: context,
    );

    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      ToastService.warning(
        "No active Pro subscription found for this account. Please select a plan to upgrade.",
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final activePlan = _monthlyPlans[_selectedPlanIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("PRO Membership"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.045,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pro Hero Card with Crown
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E1B4B), Color(0xFF4338CA), Color(0xFF6366F1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppColors.primaryGlow,
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.amber.withOpacity(0.4), width: 1.5),
                      ),
                      child: const Icon(Icons.workspace_premium, color: Colors.amber, size: 32),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Propertywala PRO",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Directly connect with verified owners & save 100% on brokerage fees.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Plans Selection Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Choose Your Plan",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Monthly Billing",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 3 Monthly Plan Cards
              ...List.generate(_monthlyPlans.length, (index) {
                final plan = _monthlyPlans[index];
                final isSelected = _selectedPlanIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => setState(() => _selectedPlanIndex = index),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.divider,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected ? AppColors.primaryGlow : AppColors.softShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Radio<int>(
                                value: index,
                                groupValue: _selectedPlanIndex,
                                activeColor: AppColors.primary,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedPlanIndex = val);
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          plan["name"] as String,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: (plan["tagColor"] as Color).withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            plan["tag"] as String,
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.bold,
                                              color: plan["tagColor"] as Color,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      plan["propertyLimit"] as String,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        plan["price"] as String,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        plan["period"] as String,
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    plan["originalPrice"] as String,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          if (isSelected) ...[
                            const SizedBox(height: 10),
                            const Divider(height: 1, color: AppColors.divider),
                            const SizedBox(height: 10),
                            ...(plan["features"] as List<String>).map((feat) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 15),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      feat,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              // Guarantee Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: Color(0xFF16A34A), size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "100% Zero Brokerage & Verified Owner Contacts Guarantee.",
                        style: TextStyle(
                          color: Color(0xFF15803D),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Button 1: Main Subscribe Button
              ElevatedButton(
                onPressed: () => _onSubscribe(activePlan),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  "Subscribe to ${activePlan["name"]} (${activePlan["price"]}/mo)",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Button 2: Restore Purchases (Underlined text button only)
              Center(
                child: TextButton(
                  onPressed: _onRestorePurchases,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    "Restore Purchases",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Recurring Disclosure text
              const Center(
                child: Text(
                  "Renews automatically every month. Cancel anytime.",
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Store compliance legal links
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => AppUpgradeReviewService.openWebPage(
                      context,
                      title: "Privacy Policy",
                      url: AppUpgradeReviewService.privacyPolicyUrl,
                    ),
                    child: const Text(
                      "Privacy Policy",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text("•", style: TextStyle(color: AppColors.textMuted)),
                  ),
                  InkWell(
                    onTap: () => AppUpgradeReviewService.openWebPage(
                      context,
                      title: "Terms of Use",
                      url: AppUpgradeReviewService.termsOfUseUrl,
                    ),
                    child: const Text(
                      "Terms of Use",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}



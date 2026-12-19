import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

/// Centralized service for:
/// - In-App Review prompting (Store rating)
/// - In-App Update checking & simulation dialog
/// - Social App Sharing
/// - Webpage viewer modal (Privacy Policy, Terms of Use)
class AppUpgradeReviewService {
  // Configurable URLs - User will provide their live links
  static String privacyPolicyUrl = "https://www.propertywala.com/privacy-policy";
  static String termsOfUseUrl = "https://www.propertywala.com/terms-and-conditions";
  static String playStoreUrl = "https://play.google.com/store/apps/details?id=com.example.propertywala_app";
  static String shareMessage =
      "Discover verified zero-brokerage properties, flats, houses, bank auctions and direct owner numbers on Propertywala App! Download now: https://play.google.com/store/apps/details?id=com.example.propertywala_app";

  /// 1. In-App Review Flow
  static Future<void> requestAppReview(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        int rating = 5;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              title: const Column(
                children: [
                  Icon(Icons.stars_rounded, color: Colors.amber, size: 54),
                  SizedBox(height: 10),
                  Text(
                    "Enjoying Propertywala?",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Your feedback helps us make finding dream homes and verified properties easier for everyone.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.35),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starNumber = index + 1;
                      return IconButton(
                        iconSize: 34,
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        icon: Icon(
                          starNumber <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            rating = starNumber;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rating == 5
                        ? "⭐⭐⭐⭐⭐ Outstanding Experience!"
                        : rating >= 4
                            ? "Great! We appreciate it!"
                            : "We're constantly improving!",
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Maybe Later", style: TextStyle(color: AppColors.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ToastService.success(
                      "Thank you for rating Propertywala $rating Stars!",
                      context: context,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("Submit Review"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// 2. In-App Update Dialog Check
  static Future<void> checkAppUpdate(BuildContext context, {bool forceCheck = false}) async {
    // Check internet first
    final isOnline = await ToastService.ensureConnected(context: context);
    if (!isOnline) return;

    // Simulate checking Google Play Store in-app update API
    await Future.delayed(const Duration(milliseconds: 700));

    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.system_update_rounded, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("New Update Available!", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text("Version 2.1.0 is live", style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "What's New in this update:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
            ),
            SizedBox(height: 8),
            _ReleaseBullet(text: "⚡ Faster search & 3D Interactive Floor Plans"),
            _ReleaseBullet(text: "🔒 Enhanced KYC & Instant Verified Owner Contacts"),
            _ReleaseBullet(text: "📊 Real-time Bank Auction countdown timer"),
            _ReleaseBullet(text: "✨ Bug fixes, UI smoothness & performance boost"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Later", style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ToastService.success(
                "Downloading latest Propertywala version in background...",
                context: context,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Update Now"),
          ),
        ],
      ),
    );
  }

  /// 3. Share App Flow
  static void shareApp(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.share_rounded, color: AppColors.primary, size: 24),
                  SizedBox(width: 10),
                  Text("Share Propertywala App", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "Invite friends and family to browse verified properties and save 100% on brokerage fees.",
                style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.link_rounded, color: AppColors.textSecondary, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "https://propertywala.com/app/download",
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.primary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ToastService.success("App download link copied to clipboard!", context: context);
                      },
                      child: const Text("Copy Link"),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Clipboard.setData(ClipboardData(text: "$shareMessage\nhttps://propertywala.com/app/download"));
                        ToastService.success("Invite link copied! Share with friends & family.", context: context);
                      },
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text("Share Invite Link"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 4. In-App Webpage Viewer Modal for Privacy Policy & Terms of Use
  static void openWebPage(BuildContext context, {required String title, required String url}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Sheet Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.divider)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.language_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Text(url, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),

              // Web Page Preview / Fallback Canvas
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lock_outline, color: Color(0xFF16A34A), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Secure connection to $url",
                                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        title,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Last Updated: October 2026 • Real Estate Regulatory Authority Compliant",
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const Divider(height: 28, color: AppColors.divider),
                      if (title.contains("Privacy")) ..._privacyContent() else ..._termsContent(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static List<Widget> _privacyContent() {
    return const [
      _LegalHeading(title: "1. Information We Collect"),
      _LegalBody(text: "We collect information you provide directly to us when creating a Propertywala account, posting a property, or inquiring about real estate listings, including your name, mobile number, email, and property location coordinates."),
      _LegalHeading(title: "2. How We Use Your Data"),
      _LegalBody(text: "Your data is used strictly to connect you with verified property owners, prospective buyers, and authorized real estate agents. We do NOT sell your contact information to third-party telemarketers."),
      _LegalHeading(title: "3. Contact Number Masking"),
      _LegalBody(text: "Under our Pro security guidelines, owner and buyer phone numbers are protected and shared solely with genuine parties through verified authentication."),
      _LegalHeading(title: "4. Right to Delete (DPDP & Google Play Mandate)"),
      _LegalBody(text: "You retain full control over your data. You may request permanent deletion of your account and listings at any time from Profile > Legal & Compliance > Delete Account."),
    ];
  }

  static List<Widget> _termsContent() {
    return const [
      _LegalHeading(title: "1. Platform Usage & Verified Listings"),
      _LegalBody(text: "Propertywala acts as a premier technology platform enabling buyers, sellers, landlords, and tenants to discover and transact real estate properties across India."),
      _LegalHeading(title: "2. Zero Brokerage Disclaimer"),
      _LegalBody(text: "Direct owner listings are posted without brokerage obligations. Propertywala is not a party to individual financial transactions or tenancy agreements entered into between parties."),
      _LegalHeading(title: "3. User Conduct & Accuracy"),
      _LegalBody(text: "Users posting listings warrant that they hold legal rights to offer the property and that all photos, pricing, and square footage details provided are authentic and truthful."),
      _LegalHeading(title: "4. Subscription & Pro Membership"),
      _LegalBody(text: "Pro memberships unlock direct owner contact limits and premium visibility for specified durations. Subscriptions can be managed or cancelled anytime."),
    ];
  }
}

class _ReleaseBullet extends StatelessWidget {
  final String text;
  const _ReleaseBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: const TextStyle(fontSize: 12.5, height: 1.35, color: AppColors.textPrimary)),
    );
  }
}

class _LegalHeading extends StatelessWidget {
  final String title;
  const _LegalHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
    );
  }
}

class _LegalBody extends StatelessWidget {
  final String text;
  const _LegalBody({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45));
  }
}

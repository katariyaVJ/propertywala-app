import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/app_upgrade_review_service.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/auth/login_screen.dart';
import 'package:propertywala_app/features/home/notifications_screen.dart';
import 'package:propertywala_app/features/home/pro_membership_screen.dart';
import 'package:propertywala_app/features/profile/edit_profile_screen.dart';
import 'package:propertywala_app/features/profile/help_support_screen.dart';
import 'package:propertywala_app/features/profile/my_properties_screen.dart';
import 'package:propertywala_app/features/saved/saved_screen.dart';
import 'package:propertywala_app/features/services/my_service_requests_screen.dart';
import 'package:propertywala_app/features/services/service_provider_register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _userName;
  late String _userPhone;
  String _userEmail = "";
  String _userCity = "Surat";
  String _userRole = "Property Owner";

  @override
  void initState() {
    super.initState();
    _loadProfileFromSession();
    _fetchLiveProfile();
  }

  void _loadProfileFromSession() {
    setState(() {
      _userName = SessionService.userName;
      _userPhone = SessionService.userPhone;
      _userEmail = SessionService.userEmail ?? "";
    });
  }

  Future<void> _fetchLiveProfile() async {
    try {
      final response = await ApiClient.instance.get(ApiConstants.profile);
      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>? ?? data;
        if (mounted) {
          setState(() {
            if (user['name'] != null && user['name'].toString().isNotEmpty) {
              _userName = user['name'].toString();
            }
            if (user['phone'] != null && user['phone'].toString().isNotEmpty) {
              _userPhone = user['phone'].toString();
            }
            if (user['email'] != null) {
              _userEmail = user['email'].toString();
            }
            if (user['city'] != null && user['city'].toString().isNotEmpty) {
              _userCity = user['city'].toString();
            }
            if (user['role'] != null && user['role'].toString().isNotEmpty) {
              _userRole = user['role'].toString();
            }
          });
          await SessionService.setLoggedIn(
            true,
            name: _userName,
            phone: _userPhone,
            email: _userEmail,
          );
        }
      }
    } catch (_) {}
  }

  void _openEditProfile() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          currentName: _userName,
          currentPhone: _userPhone,
          currentEmail: _userEmail,
          currentCity: _userCity,
          currentRole: _userRole,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _userName = result["name"] ?? _userName;
        _userPhone = result["phone"] ?? _userPhone;
        _userEmail = result["email"] ?? _userEmail;
        _userCity = result["city"] ?? _userCity;
        _userRole = result["role"] ?? _userRole;
      });
      await SessionService.setLoggedIn(
        true,
        name: _userName,
        phone: _userPhone,
        email: _userEmail,
      );
    }
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout Account", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to sign out of your Propertywala account on this device?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final nav = Navigator.of(context);
              await SessionService.logout();
              nav.pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("My Profile & Account"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. User Header Card
              Container(
                padding: EdgeInsets.all(size.width * 0.04),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(size.width * 0.035),
                  boxShadow: AppColors.softShadow,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: size.width * 0.08,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        _userName.isNotEmpty
                            ? _userName.split(" ").map((e) => e.isNotEmpty ? e[0] : "").take(2).join()
                            : "VS",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: size.width * 0.06,
                        ),
                      ),
                    ),
                    SizedBox(width: size.width * 0.04),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: size.width * 0.045,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.verified, color: Colors.blue, size: 18),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "$_userPhone • $_userCity",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: size.width * 0.033,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _userRole,
                              style: const TextStyle(
                                color: Color(0xFF10B981),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _openEditProfile,
                      icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 20),
                      tooltip: "Edit Profile",
                    ),
                  ],
                ),
              ),

              SizedBox(height: size.height * 0.02),

              // 2. High-Priority "My Properties" Management Card
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MyPropertiesScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.home_work_rounded, color: AppColors.primary, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "My Properties",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    "2 Live",
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              "View your listed properties, status & buyer inquiries",
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary, size: 16),
                    ],
                  ),
                ),
              ),

              SizedBox(height: size.height * 0.02),

              // 3. Activity Stats Row
              Row(
                children: [
                  _buildStatCard(size, "2", "Posted Listings", Icons.apartment, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyPropertiesScreen()),
                    );
                  }),
                  SizedBox(width: size.width * 0.03),
                  _buildStatCard(size, "5", "Shortlists", Icons.favorite_border, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SavedScreen()),
                    );
                  }),
                ],
              ),

              SizedBox(height: size.height * 0.02),

              // 3. Pro Membership Crown Banner
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProMembershipScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(size.width * 0.04),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E1065), Color(0xFF6D28D9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppColors.primaryGlow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.workspace_premium, color: Colors.amber, size: 28),
                      ),
                      SizedBox(width: size.width * 0.03),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Propertywala PRO",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    "FROM ₹48/MO",
                                    style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "Unlock direct owner phone numbers & save 100% brokerage.",
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
                    ],
                  ),
                ),
              ),

              SizedBox(height: size.height * 0.025),

              // ================= CATEGORY 1: EXPERT & SERVICE PROVIDER =================
              _buildCategoryHeader("EXPERT & SERVICE PROVIDER"),
              const SizedBox(height: 8),
              _buildCategoryCard([
                _buildMenuItem(
                  icon: Icons.badge_outlined,
                  title: "Register as Expert",
                  subtitle: "List yourself as an Interior, Legal, Lawyer or Bank pro",
                  iconColor: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ServiceProviderRegisterScreen()),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.assignment_outlined,
                  title: "My Service Registrations & Status",
                  subtitle: "Track approval status (Pending / Approved / Rejected)",
                  iconColor: AppColors.primary,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyServiceRequestsScreen()),
                    );
                  },
                ),
              ]),

              SizedBox(height: size.height * 0.025),

              // ================= CATEGORY 2: PREFERENCES & ALERTS =================
              _buildCategoryHeader("PREFERENCES & ALERTS"),
              const SizedBox(height: 8),
              _buildCategoryCard([
                _buildMenuItem(
                  icon: Icons.notifications_none_outlined,
                  title: "Notifications & Alerts",
                  subtitle: "Price drops, new listings & search alerts",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                    );
                  },
                ),
              ]),

              SizedBox(height: size.height * 0.025),

              // ================= CATEGORY 3: SUPPORT & ABOUT =================
              _buildCategoryHeader("SUPPORT & ABOUT"),
              const SizedBox(height: 8),
              _buildCategoryCard([
                _buildMenuItem(
                  icon: Icons.headset_mic_outlined,
                  title: "Help & Customer Support",
                  subtitle: "FAQs & customer ticket helpdesk",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: "Privacy Policy",
                  subtitle: "Review how your personal data is protected",
                  onTap: () => AppUpgradeReviewService.openWebPage(
                    context,
                    title: "Privacy Policy",
                    url: AppUpgradeReviewService.privacyPolicyUrl,
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.description_outlined,
                  title: "Terms of Use",
                  subtitle: "Read terms and platform rules",
                  onTap: () => AppUpgradeReviewService.openWebPage(
                    context,
                    title: "Terms of Use",
                    url: AppUpgradeReviewService.termsOfUseUrl,
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.star_rate_rounded,
                  title: "Rate Us",
                  subtitle: "Rate Propertywala on Google Play Store",
                  onTap: () => AppUpgradeReviewService.requestAppReview(context),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.share_rounded,
                  title: "Share App",
                  subtitle: "Invite friends to buy, rent, or post properties",
                  onTap: () => AppUpgradeReviewService.shareApp(context),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _buildMenuItem(
                  icon: Icons.logout_rounded,
                  title: "Logout Account",
                  subtitle: "Sign out of this device safely",
                  titleColor: AppColors.error,
                  onTap: _showLogoutConfirmation,
                ),
              ]),

              SizedBox(height: size.height * 0.04),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildCategoryCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildStatCard(Size size, String value, String label, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: size.height * 0.015, horizontal: size.width * 0.02),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color titleColor = AppColors.textPrimary,
    Color? iconColor,
  }) {
    final effectiveIconColor = titleColor == AppColors.error
        ? AppColors.error
        : (iconColor ?? AppColors.primary);
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: effectiveIconColor, size: 22),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: titleColor)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
    );
  }
}

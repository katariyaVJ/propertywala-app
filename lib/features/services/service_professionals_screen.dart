import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/service_approval_store.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/pro_membership_screen.dart';

class ServiceProfessionalsScreen extends StatefulWidget {
  final String serviceCategory;
  final IconData serviceIcon;
  final Color categoryColor;
  final String categoryDescription;

  const ServiceProfessionalsScreen({
    super.key,
    required this.serviceCategory,
    required this.serviceIcon,
    required this.categoryColor,
    required this.categoryDescription,
  });

  @override
  State<ServiceProfessionalsScreen> createState() => _ServiceProfessionalsScreenState();
}

class _ServiceProfessionalsScreenState extends State<ServiceProfessionalsScreen> {
  // Set to store unlocked professional IDs for this session
  final Set<String> _unlockedIds = {};

  late final List<Map<String, dynamic>> _professionals;
  List<Map<String, dynamic>> _dynamicLiveProfessionals = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _professionals = _getProfessionalsForCategory(widget.serviceCategory);
    _fetchLiveProfessionals();
  }

  Future<void> _fetchLiveProfessionals() async {
    setState(() => _isLoading = true);
    try {
      final endpoint = "${ApiConstants.services}/professionals?category=${Uri.encodeComponent(widget.serviceCategory)}";
      final response = await ApiClient.instance.get(endpoint);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<Map<String, dynamic>> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            fetched.add({
              "id": item["id"]?.toString() ?? "",
              "name": item["name"] ?? "Expert Professional",
              "firmName": item["firm_name"] ?? item["name"],
              "experience": item["experience_display"] ?? "${item["experience_years"] ?? 3}+ Years Experience",
              "expertise": (item["specializations"] is List)
                  ? (item["specializations"] as List).join(", ")
                  : (item["description"] ?? "Expert Verification & Consultation"),
              "phone": item["phone"] ?? "+91 98250 00000",
              "email": item["email"] ?? "",
              "city": item["city"] ?? "Surat",
              "rating": "${item["rating"] ?? 4.9} (${item["verified_deals_count"] ?? 100}+ Cases)",
              "unlockFee": "₹ 48",
            });
          }
        }

        if (mounted && fetched.isNotEmpty) {
          setState(() {
            _dynamicLiveProfessionals = fetched;
            _isLoading = false;
          });
        } else {
          if (mounted) setState(() => _isLoading = false);
        }
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _displayProfessionals {
    if (_dynamicLiveProfessionals.isNotEmpty) {
      return [..._dynamicLiveProfessionals, ..._professionals];
    }
    return _professionals;
  }

  List<Map<String, dynamic>> _getProfessionalsForCategory(String category) {
    final cat = category.toLowerCase();

    if (cat.contains("title") || cat.contains("verification") || cat.contains("search")) {
      return [
        {
          "id": "title_1",
          "name": "Adv. Mahendra J. Mehta",
          "firmName": "Mehta Title Investigation & Search Chambers",
          "experience": "19+ Years Experience",
          "expertise": "30-Year Search Report, Title Clearance Certificate, NA 7/12 Land Audit",
          "phone": "+91 98251 67890",
          "email": "adv.mehta@propertylaw.in",
          "city": "Surat / Ahmedabad",
          "rating": "4.9 (240 Verified Title Checks)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "title_2",
          "name": "Adv. Rajeshwari Sen",
          "firmName": "Sen Conveyancing & Land Audit Bureau",
          "experience": "13+ Years Experience",
          "expertise": "Non-Encumbrance Certificate, Revenue Record Search, RERA Due Diligence",
          "phone": "+91 98982 34120",
          "email": "rajeshwari.legal@gmail.com",
          "city": "Surat / Vadodara",
          "rating": "4.8 (115 Search Reports)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "title_3",
          "name": "Adv. Kiritbhai B. Patel",
          "firmName": "Patel & Partners Land Title Auditors",
          "experience": "24+ Years Experience",
          "expertise": "Agricultural Land Clear Title, Urban Land Ceiling, Town Planning Clearance",
          "phone": "+91 94268 77654",
          "email": "kiritbhai.patel@legal.co",
          "city": "Surat / Navsari",
          "rating": "5.0 (310 Land Audits)",
          "unlockFee": "₹ 48",
        },
      ];
    } else if (cat.contains("lawyer") || cat.contains("advocate")) {
      return [
        {
          "id": "law_1",
          "name": "Adv. Arvindbhai Trivedi",
          "firmName": "Trivedi Law Chambers & Advocates",
          "experience": "21+ Years Experience",
          "expertise": "Sale Deed Drafting, Property Registration, Power of Attorney, Civil Court Litigation",
          "phone": "+91 98241 87654",
          "email": "arvind.trivedi@lawchambers.in",
          "city": "Surat / High Court Ahmedabad",
          "rating": "4.9 (190 Cases Won)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "law_2",
          "name": "Adv. Darshan K. Solanki",
          "firmName": "Solanki & Co. Real Estate Legal Advisors",
          "experience": "15+ Years Experience",
          "expertise": "Family Property Partition, Will & Gift Deed Registry, RERA Tribunal Disputes",
          "phone": "+91 98799 33445",
          "email": "darshan@solankilegal.com",
          "city": "Surat / Adajan",
          "rating": "4.8 (145 Registries)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "law_3",
          "name": "Adv. Mital R. Vashi",
          "firmName": "Vashi Legal Solutions & Notary Public",
          "experience": "12+ Years Experience",
          "expertise": "Public Notary, Agreement to Sale, Lease Deeds & Succession Certificates",
          "phone": "+91 99092 66789",
          "email": "mital.vashi@vashilegal.in",
          "city": "Surat / Nanpura Court",
          "rating": "4.9 (210 Clients)",
          "unlockFee": "₹ 48",
        },
      ];
    } else if (cat.contains("interior") || cat.contains("vastu")) {
      return [
        {
          "id": "int_1",
          "name": "Ar. Sneha Desai",
          "firmName": "Studio Aura Architects & Vastu Consultants",
          "experience": "14+ Years Experience",
          "expertise": "Luxury Turnkey Residential Interiors, Modular Kitchen, 3D Plans & Energy Vastu",
          "phone": "+91 97270 45678",
          "email": "sneha@studioaura.in",
          "city": "Surat (Vesu / Piplod)",
          "rating": "4.9 (185 Projects Delivered)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "int_2",
          "name": "Dr. Rameshchandra Joshi",
          "firmName": "Maharshi Vedic Vastu & Interior Planning",
          "experience": "25+ Years Experience",
          "expertise": "Scientific Non-Demolition Vastu, Griha Pravesh & Residential Aura Balancing",
          "phone": "+91 98250 88990",
          "email": "dr.joshi@vedicvastu.org",
          "city": "Surat / Ahmedabad",
          "rating": "5.0 (340 Vastu Audits)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "int_3",
          "name": "Hardik Shah",
          "firmName": "UrbanSpace Interior Decorators",
          "experience": "10+ Years Experience",
          "expertise": "Budget-Friendly Flats, 2 BHK / 3 BHK Furnishing, False Ceiling & Lighting",
          "phone": "+91 99042 11234",
          "email": "hardik@urbanspace.design",
          "city": "Surat / Adajan",
          "rating": "4.8 (130 Turnkey Homes)",
          "unlockFee": "₹ 48",
        },
      ];
    } else if (cat.contains("bank") || cat.contains("loan")) {
      return [
        {
          "id": "bank_1",
          "name": "Sunil N. Parikh",
          "firmName": "Authorized Bank Loan Advisory (SBI, HDFC, ICICI)",
          "experience": "17+ Years in Banking (Ex-SBI Chief Loan Mgr)",
          "expertise": "Home Loans, Balance Transfer, Lowest Interest Rates, Loan Against Property",
          "phone": "+91 98795 12345",
          "email": "sunil.parikh@loansurvey.com",
          "city": "Surat / Ring Road",
          "rating": "4.9 (480 Loans Disbursed)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "bank_2",
          "name": "Pooja Trivedi",
          "firmName": "Apex Housing Finance & Mortgage Solutions",
          "experience": "11+ Years in Banking",
          "expertise": "Self-Employed Loan Approvals, PMAY Subsidy, Quick 3-Day In-Principle Sanctions",
          "phone": "+91 99130 98765",
          "email": "pooja@apexhousing.in",
          "city": "Surat / Citylight",
          "rating": "4.8 (240 Loans Disbursed)",
          "unlockFee": "₹ 48",
        },
        {
          "id": "bank_3",
          "name": "Ramesh R. Dave",
          "firmName": "Gujarat Banking & Mortgages Hub",
          "experience": "14+ Years in Banking",
          "expertise": "Commercial Property Loans, Plot Purchase Loans, Construction Project Finance",
          "phone": "+91 98255 11990",
          "email": "ramesh.dave@mortgagehub.co",
          "city": "Surat / Vesu",
          "rating": "4.9 (310 Sanctions)",
          "unlockFee": "₹ 48",
        },
      ];
    } else {
      return [
        {
          "id": "gen_1",
          "name": "Nirav G. Shah",
          "firmName": "Shah Property Valuation & Consulting",
          "experience": "15+ Years Experience",
          "expertise": "Government Approved Valuer, Certified Stamp Duty & Registration Consultant",
          "phone": "+91 98254 33221",
          "email": "nirav@shahvaluers.com",
          "city": "Surat / Athwa Lines",
          "rating": "4.9 (170 Audits)",
          "unlockFee": "₹ 48",
        },
      ];
    }
  }

  void _onUnlockContactTapped(Map<String, dynamic> pro) {
    final isUnlocked = _unlockedIds.contains(pro["id"]);

    if (isUnlocked) {
      _showDirectCallModal(pro);
      return;
    }

    // Show Paid Unlock Confirmation Dialog
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified_user_outlined, color: AppColors.primary, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Verified Contact Details",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pro["name"],
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Firm Name:", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Expanded(
                        child: Text(
                          "•••••••••••• (Unlock to View)",
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Experience:", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(
                        pro["experience"],
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.indigo),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Direct Contact:", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Builder(
                        builder: (context) {
                          final pStr = (pro["phone"] ?? "").toString();
                          final lastDigits = pStr.length >= 4 ? pStr.substring(pStr.length - 4) : pStr;
                          return Text(
                            "••••••••$lastDigits",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          );
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 20, color: AppColors.divider),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Access Charge:", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      Text(
                        pro["unlockFee"] ?? "₹ 48",
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.workspace_premium, size: 16, color: Colors.amber),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "PRO members get direct unmasked access to all professionals.",
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProMembershipScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E1065),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.workspace_premium, size: 16, color: Colors.amber),
                        SizedBox(width: 6),
                        Text("Upgrade to Pro", style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDirectCallModal(Map<String, dynamic> pro) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFDCFCE7),
              child: Icon(Icons.verified_outlined, color: Colors.green, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              pro["name"],
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              pro["firmName"],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.phone, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    pro["phone"],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ToastService.info("Inquiry submitted to ${pro["name"]}", context: context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Request Callback", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.serviceCategory),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProMembershipScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2E1065), Color(0xFF6D28D9)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6D28D9).withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.workspace_premium, size: 15, color: Colors.amber),
                      SizedBox(width: 4),
                      Text(
                        "PRO",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Notice about Blurred Contact & Firm Name (Paid Plan Only)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.primary.withValues(alpha: 0.06),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Note: Firm name and contact details are accessible with Paid Plan or Pro Membership.",
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),

            // Professionals List
            Expanded(
              child: ValueListenableBuilder<List<RegisteredServiceItem>>(
                valueListenable: ServiceApprovalStore.instance.notifier,
                builder: (context, _, child) {
                  // Merge default professionals with admin-approved live registered professionals
                  final approvedItems = ServiceApprovalStore.instance.getApprovedForCategory(widget.serviceCategory);
                  final approvedProMaps = approvedItems.map((e) => e.toProMap()).toList();
                  final combinedList = [...approvedProMaps, ..._displayProfessionals];

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: _fetchLiveProfessionals,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: combinedList.length,
                      itemBuilder: (context, index) {
                      final pro = combinedList[index];
                      final isUnlocked = SessionService.canViewContact() || _unlockedIds.contains(pro["id"]);

                      return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isUnlocked ? Colors.green.shade400 : AppColors.divider),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Header: Person Name & Verification Badge
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: widget.categoryColor.withValues(alpha: 0.12),
                                child: Text(
                                  pro["name"][0],
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: widget.categoryColor),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            pro["name"],
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.green.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.verified, size: 12, color: Colors.green),
                                              SizedBox(width: 3),
                                              Text(
                                                "Verified",
                                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    // 2. Experience
                                    Row(
                                      children: [
                                        const Icon(Icons.work_history_outlined, size: 13, color: AppColors.primary),
                                        const SizedBox(width: 4),
                                        Text(
                                          pro["experience"],
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: 10),

                          // 3. Firm Name (Blurred if Not Unlocked / Paid Plan Only)
                          InkWell(
                            onTap: () => _onUnlockContactTapped(pro),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.business_outlined, size: 16, color: AppColors.textSecondary),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Firm: ",
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                                  ),
                                  Expanded(
                                    child: isUnlocked
                                        ? Text(
                                            pro["firmName"],
                                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: widget.categoryColor),
                                          )
                                        : ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: Stack(
                                              alignment: Alignment.centerLeft,
                                              children: [
                                                ImageFiltered(
                                                  imageFilter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
                                                  child: Text(
                                                    pro["firmName"],
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight: FontWeight.bold,
                                                      color: widget.categoryColor,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withValues(alpha: 0.05),
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(color: AppColors.divider),
                                                  ),
                                                  child: const Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.lock_outline, size: 11, color: AppColors.textSecondary),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        "Paid Plan Only",
                                                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // 4. Phone Number (Blurred if Not Unlocked / Paid Plan Only)
                          InkWell(
                            onTap: () => _onUnlockContactTapped(pro),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Icon(Icons.phone_outlined, size: 16, color: AppColors.textSecondary),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Phone: ",
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                                  ),
                                  Expanded(
                                    child: isUnlocked
                                        ? Text(
                                            pro["phone"],
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                          )
                                        : ClipRRect(
                                            borderRadius: BorderRadius.circular(4),
                                            child: Stack(
                                              alignment: Alignment.centerLeft,
                                              children: [
                                                ImageFiltered(
                                                  imageFilter: ImageFilter.blur(sigmaX: 6.5, sigmaY: 6.5),
                                                  child: Text(
                                                    pro["phone"],
                                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.black.withValues(alpha: 0.05),
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(color: AppColors.divider),
                                                  ),
                                                  child: const Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(Icons.lock_outline, size: 11, color: AppColors.textSecondary),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        "Paid Plan Only",
                                                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // 5. City and Experience Info
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  pro["city"] ?? "Ahmedabad",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Action Buttons
                          SizedBox(
                            width: double.infinity,
                            child: isUnlocked
                                ? ElevatedButton.icon(
                                    onPressed: () => _showDirectCallModal(pro),
                                    icon: const Icon(Icons.contact_phone_outlined, size: 16),
                                    label: const Text("View Contact Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                    ),
                                  )
                                : ElevatedButton.icon(
                                    onPressed: () => _onUnlockContactTapped(pro),
                                    icon: const Icon(Icons.lock_outline, size: 16),
                                    label: const Text("View Contact Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              );
            },
          ),
        ),
      ],
    ),
  ),
);
  }
}
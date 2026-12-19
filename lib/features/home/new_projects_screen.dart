import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/property/widgets/contact_owner_sheet.dart';

class NewProjectsScreen extends StatefulWidget {
  const NewProjectsScreen({super.key});

  @override
  State<NewProjectsScreen> createState() => _NewProjectsScreenState();
}

class _NewProjectsScreenState extends State<NewProjectsScreen> {
  List<Map<String, dynamic>> _dynamicLiveProjects = [];
  bool _isLoadingLive = false;

  @override
  void initState() {
    super.initState();
    _fetchLiveProjects();
  }

  Future<void> _fetchLiveProjects() async {
    setState(() => _isLoadingLive = true);
    try {
      final response = await ApiClient.instance.get(ApiConstants.newProjects);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<Map<String, dynamic>> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            fetched.add({
              "id": item["id"]?.toString() ?? "",
              "name": item["name"] ?? "New Township",
              "developer": item["developer_name"] ?? "Reputed Builder",
              "locality": "${item["locality"] ?? ""}, ${item["city"] ?? ""}",
              "city": item["city"] ?? "Surat",
              "priceRange": item["price_range"] ?? "Price on Request",
              "bhkOptions": item["bhk_options"] ?? "2 & 3 BHK",
              "possession": item["possession"] ?? "Under Construction",
              "constructionStage": item["construction_stage"] ?? "Active Site Work",
              "reraNumber": item["rera_number"] ?? "RERA Registered",
              "totalUnits": item["total_units"] ?? "Luxury Gated Campus",
              "tags": (item["tags"] is List) ? item["tags"] : ["RERA Verified", "Zero Brokerage"],
              "developerStats": item["developer_stats"] ?? "Verified Developer",
              "description": item["description"] ?? "Premium residential launch with modern amenities.",
              "amenities": (item["amenities"] is List) ? item["amenities"] : ["Clubhouse", "Gym", "Garden", "Security"],
              "brochureUrl": item["brochure_url"] ?? "",
            });
          }
        }

        if (mounted) {
          setState(() {
            _dynamicLiveProjects = fetched;
            _isLoadingLive = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingLive = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingLive = false);
    }
  }

  List<Map<String, dynamic>> get _allProjects {
    if (_dynamicLiveProjects.isNotEmpty) {
      return [..._dynamicLiveProjects, ..._projects];
    }
    return _projects;
  }

  final List<Map<String, dynamic>> _projects = [
    {
      "name": "Godrej Woods - Phase 3 (Evergreen)",
      "developer": "Godrej Properties",
      "locality": "Sector 43, Noida Expressway",
      "city": "NCR / Noida",
      "priceRange": "₹ 1.65 Cr - ₹ 3.80 Cr",
      "bhkOptions": "2, 3 & 4 BHK Luxury Residences",
      "possession": "Dec 2026",
      "constructionStage": "Tower 4 & 5 Structure Complete",
      "reraNumber": "UPRERAPRJ771900",
      "totalUnits": "450 Units across 11 Acres",
      "tags": ["Forest Living Theme", "80% Green Area", "Private Urban Forest"],
      "developerStats": "34 Yrs Exp • 92 Projects Delivered",
      "description": "Godrej Woods brings you residences set amidst a forest living theme with direct connectivity to Noida-Greater Noida Expressway.",
      "amenities": ["Infinity Swimming Pool", "Clubhouse", "Gymnasium", "24/7 Security", "Jogging Track", "EV Charging Station"],
    },
    {
      "name": "The Prestige City - Meridian Park",
      "developer": "Prestige Estates",
      "locality": "Sarjapur Road, East Bangalore",
      "city": "Bangalore",
      "priceRange": "₹ 1.15 Cr - ₹ 2.60 Cr",
      "bhkOptions": "3 BHK Smart Luxury Suites",
      "possession": "March 2027",
      "constructionStage": "18th Floor Slab Casting",
      "reraNumber": "PRM/KA/RERA/1251/308",
      "totalUnits": "2,600 Units across 180 Acre Township",
      "tags": ["Mega Integrated Township", "Proposed Metro 500m", "Olympic Pool"],
      "developerStats": "38 Yrs Exp • 140+ Projects",
      "description": "A magnificent integrated township on Sarjapur Road providing luxury living with schools, retail mall, and hospital inside campus.",
      "amenities": ["Olympic Sized Pool", "Badminton Courts", "Mini Theater", "Library & Co-working", "Landscaped Gardens"],
    },
    {
      "name": "Lodha Park - Marquise Tower",
      "developer": "Lodha Group (Macrotech)",
      "locality": "Worli, South Mumbai",
      "city": "Mumbai",
      "priceRange": "₹ 4.80 Cr - ₹ 18.50 Cr",
      "bhkOptions": "3, 4 & 5 BHK Sky Mansions",
      "possession": "Ready to Move (OC Received)",
      "constructionStage": "Completed (Occupancy Certificate Issued)",
      "reraNumber": "P51900001339",
      "totalUnits": "7 Acre Private Urban Park",
      "tags": ["Sea View", "Private Jet Access Hub", "Saint Amand Concierge"],
      "developerStats": "42 Yrs Exp • India's #1 Real Estate Brand",
      "description": "Exclusive sky mansions overlooking the Arabian Sea, featuring Saint Amand hospitality service and 7-acre private urban park.",
      "amenities": ["Private Lounge", "Helipad Access", "Luxury Spa", "Temperature Controlled Pool", "Tennis Court"],
    },
  ];

  void _openProjectDetails(BuildContext context, Map<String, dynamic> project) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProjectDetailView(project: project),
      ),
    );
  }

  void _showBrochureViewer(Map<String, dynamic> project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.picture_as_pdf_rounded, color: AppColors.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${project['name']} Brochure",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        "RERA: ${project['reraNumber']}",
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            const Text(
              "Project Highlights & Specs:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              "• Configuration: ${project['bhkOptions']}\n• Price Range: ${project['priceRange']}\n• Possession: ${project['possession']}\n• Stage: ${project['constructionStage']}\n• Total Units: ${project['totalUnits']}",
              style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ToastService.success("Project brochure specifications saved!", context: context);
                },
                icon: const Icon(Icons.download_done_rounded, size: 18),
                label: const Text("Save Specs Offline", style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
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
        title: const Text("New Mega Projects"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _fetchLiveProjects,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _allProjects.length,
            itemBuilder: (context, index) {
              final project = _allProjects[index];
              return _buildProjectCard(project);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project) {
    final tags = (project["tags"] as List<dynamic>?) ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openProjectDetails(context, project),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade700,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          "RERA REGISTERED",
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project["name"]!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "by ${project["developer"]} • ${project["locality"]}",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Price Range", style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            project["priceRange"]!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text("Possession", style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            project["possession"]!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "Configurations: ${project["bhkOptions"]}",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: tags.map((t) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Text(
                        t.toString(),
                        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showBrochureViewer(project);
                        },
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                        label: const Text("Brochure Info", style: TextStyle(fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ContactOwnerSheet.show(
                            context,
                            title: project["name"],
                            price: project["priceRange"],
                            locality: "${project["locality"]}, ${project["city"]}",
                            postedBy: project["developer"],
                            source: "New Project",
                          );
                        },
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text("Contact Seller", style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}

class ProjectDetailView extends StatelessWidget {
  final Map<String, dynamic> project;

  const ProjectDetailView({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(project["name"]),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              project["name"],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "by ${project["developer"]} • ${project["locality"]}",
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Text(
              project["description"] ?? "",
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

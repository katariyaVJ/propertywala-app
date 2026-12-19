import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/property/property_details_screen.dart';

class PropertyComparisonScreen extends StatefulWidget {
  final List<Map<String, dynamic>>? initialProperties;

  const PropertyComparisonScreen({
    super.key,
    this.initialProperties,
  });

  @override
  State<PropertyComparisonScreen> createState() => _PropertyComparisonScreenState();
}

class _PropertyComparisonScreenState extends State<PropertyComparisonScreen> {
  late List<Map<String, dynamic>> _properties;

  final List<Map<String, dynamic>> _defaultCompareData = [
    {
      "title": "3 BHK Luxury Apartment in Godrej Woods",
      "locality": "Sector 43, Noida",
      "price": "₹ 1.45 Cr",
      "pricePerSqft": "@ ₹ 8,500/sq.ft",
      "bhk": "3 BHK",
      "area": "1,700 sq.ft",
      "postedBy": "Owner",
      "furnishing": "Semi-Furnished",
      "possession": "Ready to Move",
      "floor": "12th of 24",
      "facing": "North-East",
      "rera": "UPRERAPRJ7719",
      "localityScore": "4.8 ★",
      "amenities": ["Gym", "Pool", "Power Backup", "Clubhouse", "24/7 Security", "EV Charging"],
      "maintenance": "₹ 4,500/mo",
    },
    {
      "title": "2 BHK Furnished Flat near Metro Station",
      "locality": "Andheri West, Mumbai",
      "price": "₹ 85 Lakhs",
      "pricePerSqft": "@ ₹ 11,200/sq.ft",
      "bhk": "2 BHK",
      "area": "760 sq.ft",
      "postedBy": "Verified Agent",
      "furnishing": "Fully Furnished",
      "possession": "Ready to Move",
      "floor": "6th of 14",
      "facing": "East",
      "rera": "P51800028911",
      "localityScore": "4.6 ★",
      "amenities": ["Gym", "Lift", "Power Backup", "24/7 Security"],
      "maintenance": "₹ 3,200/mo",
    },
    {
      "title": "4 BHK Independent Gated Villa",
      "locality": "Whitefield, Bangalore",
      "price": "₹ 2.80 Cr",
      "pricePerSqft": "@ ₹ 9,300/sq.ft",
      "bhk": "4 BHK",
      "area": "3,000 sq.ft",
      "postedBy": "Builder",
      "furnishing": "Unfurnished",
      "possession": "Dec 2026",
      "floor": "G + 2 Villa",
      "facing": "Vastu East",
      "rera": "PRM/KA/RERA/1251",
      "localityScore": "4.7 ★",
      "amenities": ["Private Garden", "Gym", "Pool", "Clubhouse", "Tennis Court", "EV Charging"],
      "maintenance": "₹ 8,000/mo",
    },
  ];

  @override
  void initState() {
    super.initState();
    _properties = widget.initialProperties ?? _defaultCompareData;
  }

  void _removeProperty(int index) {
    if (_properties.length <= 2) {
      ToastService.warning(
        "At least 2 properties required for side-by-side comparison.",
        context: context,
      );
      return;
    }
    setState(() {
      _properties.removeAt(index);
    });
    ToastService.info(
      "Property removed from comparison table.",
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Side-by-Side Comparison"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: "Share Comparison",
            onPressed: () {
              ToastService.success(
                "Comparison link copied to clipboard!",
                context: context,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Summary Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.012),
              color: AppColors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Comparing ${_properties.length} Properties",
                    style: TextStyle(
                      fontSize: size.width * 0.038,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Scroll horizontally →",
                      style: TextStyle(
                        fontSize: size.width * 0.03,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),

            // Main Comparison Table
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: size.height * 0.02),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fixed Criteria Column
                      _buildCriteriaColumn(size),
                      SizedBox(width: size.width * 0.03),

                      // Dynamic Property Columns
                      ...List.generate(_properties.length, (index) {
                        return _buildPropertyColumn(size, _properties[index], index);
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCriteriaColumn(Size size) {
    final criteria = [
      "Property Info",
      "Total Price",
      "Rate per Sq.ft",
      "Configuration",
      "Super Built-up",
      "Possession Status",
      "Furnishing",
      "Floor Level",
      "Facing / Vastu",
      "Locality Rating",
      "Monthly Maintenance",
      "RERA Approved",
      "Key Amenities",
      "Contact Poster",
    ];

    return Container(
      width: size.width * 0.32,
      margin: const EdgeInsets.only(top: 140), // Offset for top card header
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: criteria.map((c) {
          return Container(
            height: c == "Key Amenities" ? 90 : 54,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.8)),
            ),
            child: Text(
              c,
              style: TextStyle(
                fontSize: size.width * 0.032,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPropertyColumn(Size size, Map<String, dynamic> prop, int index) {
    final amenities = prop["amenities"] as List<String>;

    return Container(
      width: size.width * 0.58,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card with remove button
          Stack(
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        prop["postedBy"],
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      prop["title"],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: size.width * 0.035,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prop["locality"],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              if (_properties.length > 2)
                Positioned(
                  top: 4,
                  right: 4,
                  child: InkWell(
                    onTap: () => _removeProperty(index),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 14, color: AppColors.error),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // 1. Total Price
          _buildRowValue(size, prop["price"], isHighlight: true, height: 54),
          // 2. Rate per sqft
          _buildRowValue(size, prop["pricePerSqft"], height: 54),
          // 3. Configuration
          _buildRowValue(size, prop["bhk"], height: 54),
          // 4. Area
          _buildRowValue(size, prop["area"], height: 54),
          // 5. Possession
          _buildRowValue(size, prop["possession"], isBadge: true, badgeColor: Colors.green, height: 54),
          // 6. Furnishing
          _buildRowValue(size, prop["furnishing"], height: 54),
          // 7. Floor
          _buildRowValue(size, prop["floor"], height: 54),
          // 8. Facing
          _buildRowValue(size, prop["facing"], height: 54),
          // 9. Locality Score
          _buildRowValue(size, prop["localityScore"], isBadge: true, badgeColor: Colors.amber.shade800, height: 54),
          // 10. Maintenance
          _buildRowValue(size, prop["maintenance"], height: 54),
          // 11. RERA Approved
          _buildRowValue(size, "Verified (${prop["rera"]})", isBadge: true, badgeColor: AppColors.primary, height: 54),

          // 12. Amenities
          Container(
            height: 90,
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.8)),
            ),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: amenities.take(4).map((a) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(a, style: const TextStyle(fontSize: 10, color: AppColors.textPrimary)),
                );
              }).toList(),
            ),
          ),

          // 13. CTA
          Container(
            height: 54,
            alignment: Alignment.center,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PropertyDetailsScreen(
                        title: prop["title"],
                        locality: prop["locality"],
                        price: prop["price"],
                        pricePerSqft: prop["pricePerSqft"],
                        bhk: prop["bhk"],
                        area: prop["area"],
                        postedBy: prop["postedBy"],
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("View Details", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowValue(
    Size size,
    String value, {
    bool isHighlight = false,
    bool isBadge = false,
    Color? badgeColor,
    double height = 54,
  }) {
    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.8)),
      ),
      child: isBadge
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (badgeColor ?? AppColors.primary).withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: badgeColor ?? AppColors.primary,
                ),
              ),
            )
          : Text(
              value,
              style: TextStyle(
                fontSize: isHighlight ? size.width * 0.042 : size.width * 0.035,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
                color: isHighlight ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
    );
  }
}

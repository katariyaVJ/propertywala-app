import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';
import 'package:propertywala_app/features/home/widgets/filter_bottom_sheet.dart';
import 'package:propertywala_app/features/home/widgets/property_card.dart';
import 'package:propertywala_app/features/property/property_details_screen.dart';
import 'package:propertywala_app/features/property/widgets/contact_owner_sheet.dart';

class PropertyListScreen extends StatefulWidget {
  final String title;
  final String? locality;
  final String category; // Buy, Rent, All
  final String propertyType; // Residential, Commercial, Plots

  const PropertyListScreen({
    super.key,
    required this.title,
    this.locality,
    this.category = "Buy",
    this.propertyType = "Residential",
  });

  @override
  State<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> {
  String _selectedSort = "Relevance";
  String? _activeBhkFilter;
  String? _activePostedByFilter;
  bool _isLoading = false;
  final TextEditingController _areaSearchController = TextEditingController();
  String _searchAreaQuery = "";
  List<Map<String, dynamic>> _dynamicLiveProperties = [];

  @override
  void initState() {
    super.initState();
    _fetchLiveProperties();
  }

  Future<void> _fetchLiveProperties() async {
    setState(() => _isLoading = true);
    try {
      String endpoint = ApiConstants.properties;
      final params = <String>[];
      if (widget.category == "Rent") {
        params.add("intent=Rent");
      } else if (widget.category == "Buy") {
        params.add("intent=Sell");
      }
      if (widget.locality != null && widget.locality!.isNotEmpty) {
        params.add("city=${Uri.encodeComponent(widget.locality!)}");
      }
      if (params.isNotEmpty) {
        endpoint = "$endpoint?${params.join("&")}";
      }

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
              "code": item["property_code"]?.toString() ?? "",
              "title": item["title"]?.toString() ?? "Verified Property",
              "locality": "${item["locality"] ?? ""}, ${item["city"] ?? ""}",
              "price": item["price_display"]?.toString() ?? "₹ ${(item["price"] ?? 0)}",
              "priceRaw": (item["price"] is num) ? (item["price"] as num).toDouble() / 100000 : 50.0,
              "pricePerSqft": item["price_per_sqft"]?.toString() ?? "",
              "bhk": item["bhk"]?.toString() ?? item["property_sub_type"]?.toString() ?? "Apartment",
              "area": "${item["area_value"] ?? ""} ${item["area_unit"] ?? "sq.ft"}",
              "postedBy": item["posted_by_role"]?.toString() ?? "Owner",
              "type": item["asset_type"] ?? "Residential",
              "intent": item["intent"] ?? "Buy",
              "verified": item["is_verified"] ?? true,
              "imageUrl": item["cover_image"]?["image_url"]?.toString(),
            });
          }
        }

        if (mounted && fetched.isNotEmpty) {
          setState(() {
            _dynamicLiveProperties = fetched;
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

  @override
  void dispose() {
    _areaSearchController.dispose();
    super.dispose();
  }

  // Comprehensive Catalog of Properties
  final List<Map<String, dynamic>> _masterProperties = [
    {
      "title": "3 BHK Luxury Apartment in Godrej Woods",
      "locality": "Sector 43, Noida",
      "price": "₹ 1.45 Cr",
      "priceRaw": 145.0,
      "pricePerSqft": "@ ₹ 8,500/sq.ft",
      "bhk": "3 BHK",
      "area": "1,700 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "2 BHK Furnished Flat near Metro Station",
      "locality": "Andheri West, Mumbai",
      "price": "₹ 85 Lakhs",
      "priceRaw": 85.0,
      "pricePerSqft": "@ ₹ 11,200/sq.ft",
      "bhk": "2 BHK",
      "area": "760 sq.ft",
      "postedBy": "Verified Agent",
      "type": "Residential",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "4 BHK Independent Gated Villa",
      "locality": "Whitefield, Bangalore",
      "price": "₹ 2.80 Cr",
      "priceRaw": 280.0,
      "pricePerSqft": "@ ₹ 9,300/sq.ft",
      "bhk": "4 BHK",
      "area": "3,000 sq.ft",
      "postedBy": "Builder",
      "type": "Residential",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "1 BHK Modern Compact Studio",
      "locality": "Bandra West, Mumbai",
      "price": "₹ 62 Lakhs",
      "priceRaw": 62.0,
      "pricePerSqft": "@ ₹ 14,000/sq.ft",
      "bhk": "1 BHK",
      "area": "440 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Buy",
      "verified": false,
    },
    {
      "title": "2 BHK Prime Garden View Apartment",
      "locality": "Vesu, Surat",
      "price": "₹ 68 Lakhs",
      "priceRaw": 68.0,
      "pricePerSqft": "@ ₹ 5,200/sq.ft",
      "bhk": "2 BHK",
      "area": "1,310 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "Grade-A Corporate Office Space",
      "locality": "Prahlad Nagar, Ahmedabad",
      "price": "₹ 1.15 Cr",
      "priceRaw": 115.0,
      "pricePerSqft": "@ ₹ 9,500/sq.ft",
      "bhk": "Commercial",
      "area": "1,210 sq.ft",
      "postedBy": "Verified Agent",
      "type": "Commercial",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "High-Street Ground Floor Retail Shop",
      "locality": "Adajan, Surat",
      "price": "₹ 95 Lakhs",
      "priceRaw": 95.0,
      "pricePerSqft": "@ ₹ 19,000/sq.ft",
      "bhk": "Commercial",
      "area": "500 sq.ft",
      "postedBy": "Builder",
      "type": "Commercial",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "Gated Society NA Residential Plot",
      "locality": "Dumas Road, Surat",
      "price": "₹ 75 Lakhs",
      "priceRaw": 75.0,
      "pricePerSqft": "@ ₹ 3,750/sq.ft",
      "bhk": "Plot",
      "area": "2,000 sq.ft",
      "postedBy": "Owner",
      "type": "Plots / Land",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "3 BHK Premium Tenament Row House",
      "locality": "Adajan, Surat",
      "price": "₹ 92 Lakhs",
      "priceRaw": 92.0,
      "pricePerSqft": "@ ₹ 5,100/sq.ft",
      "bhk": "3 BHK",
      "area": "1,800 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Buy",
      "verified": true,
    },
    {
      "title": "Fertile Organic Farm Land with Borewell",
      "locality": "Olpad Road, Surat",
      "price": "₹ 1.20 Cr",
      "priceRaw": 120.0,
      "pricePerSqft": "@ ₹ 48 Lakhs/Vigha",
      "bhk": "Farm Land",
      "area": "2.5 Vighas",
      "postedBy": "Owner",
      "type": "Plots / Land",
      "intent": "Buy",
      "verified": true,
    },
    // Dedicated Verified Rental Properties
    {
      "title": "2 BHK Semi-Furnished Flat in Prime Locality",
      "locality": "Vesu, Surat",
      "price": "₹ 24,000 / mo",
      "priceRaw": 24000.0,
      "pricePerSqft": "Deposit: ₹ 50,000",
      "bhk": "2 BHK",
      "area": "1,150 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Rent",
      "verified": true,
    },
    {
      "title": "3 BHK Fully Furnished High-Rise Apartment",
      "locality": "Prahlad Nagar, Ahmedabad",
      "price": "₹ 38,000 / mo",
      "priceRaw": 38000.0,
      "pricePerSqft": "Deposit: ₹ 80,000",
      "bhk": "3 BHK",
      "area": "1,650 sq.ft",
      "postedBy": "Verified Agent",
      "type": "Residential",
      "intent": "Rent",
      "verified": true,
    },
    {
      "title": "1 BHK Cozy Studio Flat near Metro",
      "locality": "Andheri West, Mumbai",
      "price": "₹ 32,000 / mo",
      "priceRaw": 32000.0,
      "pricePerSqft": "Deposit: ₹ 75,000",
      "bhk": "1 BHK",
      "area": "520 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Rent",
      "verified": true,
    },
    {
      "title": "Fully Furnished Corporate Office Suite",
      "locality": "Ring Road, Surat",
      "price": "₹ 55,000 / mo",
      "priceRaw": 55000.0,
      "pricePerSqft": "Deposit: ₹ 1.5 Lakhs",
      "bhk": "Commercial",
      "area": "1,050 sq.ft",
      "postedBy": "Builder",
      "type": "Commercial",
      "intent": "Rent",
      "verified": true,
    },
    {
      "title": "3 BHK Spacious Tenament for Rent",
      "locality": "Pal, Surat",
      "price": "₹ 28,000 / mo",
      "priceRaw": 28000.0,
      "pricePerSqft": "Deposit: ₹ 60,000",
      "bhk": "3 BHK",
      "area": "1,600 sq.ft",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Rent",
      "verified": true,
    },
    {
      "title": "Fenced Farm House for Weekend Lease",
      "locality": "Kamrej, Surat",
      "price": "₹ 45,000 / mo",
      "priceRaw": 45000.0,
      "pricePerSqft": "Deposit: ₹ 1 Lakh",
      "bhk": "Farm House",
      "area": "1 Vigha",
      "postedBy": "Owner",
      "type": "Residential",
      "intent": "Rent",
      "verified": true,
    },
  ];

  List<Map<String, dynamic>> get _filteredProperties {
    final List<Map<String, dynamic>> combined = [];

    // 1. Newly posted properties from PropertyStore
    for (final prop in PropertyStore.instance.listings) {
      combined.add({
        "id": prop.id,
        "code": "",
        "title": prop.title,
        "locality": prop.locality,
        "price": prop.price,
        "priceRaw": 75.0,
        "pricePerSqft": "",
        "bhk": prop.propertyType,
        "area": "Verified Area",
        "postedBy": prop.role,
        "type": "Residential",
        "intent": "Buy",
        "verified": true,
      });
    }

    // 2. Dynamic live properties from API
    if (_dynamicLiveProperties.isNotEmpty) {
      combined.addAll(_dynamicLiveProperties);
    } else {
      // 3. Fallback master properties
      combined.addAll(_masterProperties);
    }

    List<Map<String, dynamic>> list = List.from(combined);

    // Filter by Intent (Buy vs Rent)
    if (widget.category == "Rent") {
      list = list.where((p) => p["intent"] == "Rent").toList();
    } else if (widget.category == "Buy") {
      list = list.where((p) => p["intent"] == "Buy").toList();
    }

    // Filter by BHK
    if (_activeBhkFilter != null && _activeBhkFilter != "All") {
      list = list.where((p) => p["bhk"] == _activeBhkFilter).toList();
    }

    // Filter by PostedBy
    if (_activePostedByFilter != null && _activePostedByFilter != "All") {
      list = list.where((p) => p["postedBy"] == _activePostedByFilter).toList();
    }

    // Filter by User's Preferred Area Search Input
    if (_searchAreaQuery.trim().isNotEmpty) {
      final q = _searchAreaQuery.trim().toLowerCase();
      list = list.where((p) {
        final loc = (p["locality"] as String? ?? "").toLowerCase();
        final title = (p["title"] as String? ?? "").toLowerCase();
        return loc.contains(q) || title.contains(q);
      }).toList();
    }

    // Apply Sorting
    if (_selectedSort == "Price: Low to High") {
      list.sort((a, b) => (a["priceRaw"] as double).compareTo(b["priceRaw"] as double));
    } else if (_selectedSort == "Price: High to Low") {
      list.sort((a, b) => (b["priceRaw"] as double).compareTo(a["priceRaw"] as double));
    } else if (_selectedSort == "Verified First") {
      list.sort((a, b) => (b["verified"] == true ? 1 : 0).compareTo(a["verified"] == true ? 1 : 0));
    }

    return list;
  }

  void _openFilterSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        initialIntent: widget.category == "Rent" ? "Rent" : "Buy",
        initialBhk: _activeBhkFilter,
        initialPostedBy: _activePostedByFilter,
        lockIntent: widget.category == "Buy" || widget.category == "Rent",
      ),
    );

    if (result != null) {
      setState(() {
        if (result["bhk"] != null && result["bhk"] != "All") {
          _activeBhkFilter = result["bhk"];
        }
        if (result["postedBy"] != null && result["postedBy"] != "All") {
          _activePostedByFilter = result["postedBy"];
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final properties = _filteredProperties;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(
            fontSize: size.width * 0.045,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.primary),
            tooltip: "Filter",
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Active Filters Row (Only shown when user selects custom filters)
            if (_activeBhkFilter != null || _activePostedByFilter != null)
              Container(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: 8),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (_activeBhkFilter != null) ...[
                              _buildActiveFilterChip(
                                label: _activeBhkFilter!,
                                onClear: () => setState(() => _activeBhkFilter = null),
                              ),
                            ],
                            if (_activePostedByFilter != null) ...[
                              if (_activeBhkFilter != null) const SizedBox(width: 8),
                              _buildActiveFilterChip(
                                label: "By: $_activePostedByFilter",
                                onClear: () => setState(() => _activePostedByFilter = null),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _activeBhkFilter = null;
                          _activePostedByFilter = null;
                        });
                      },
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text("Clear All", style: TextStyle(fontSize: 11, color: Colors.redAccent)),
                    ),
                  ],
                ),
              ),

            // Area / Locality Search Bar (Below Filter Row)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              color: AppColors.white,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: TextField(
                  controller: _areaSearchController,
                  onChanged: (val) {
                    setState(() {
                      _searchAreaQuery = val;
                    });
                  },
                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: "Search preferred area (e.g. Vesu, Andheri, Whitefield)...",
                    hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.primary),
                    suffixIcon: _searchAreaQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18, color: AppColors.textSecondary),
                            onPressed: () {
                              _areaSearchController.clear();
                              setState(() {
                                _searchAreaQuery = "";
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),

            // Properties List or Zero-Results View (with Skeleton Shimmer and Pull-to-Refresh)
            Expanded(
              child: _isLoading
                  ? ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: size.height * 0.01),
                      itemCount: 4,
                      itemBuilder: (context, index) => const PropertyCardSkeleton(),
                    )
                  : properties.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: "No Matching Properties",
                          subtitle: "Try resetting your filters or expanding your budget range.",
                          buttonText: "Reset All Filters",
                          onButtonPressed: () {
                            setState(() {
                              _activeBhkFilter = null;
                              _activePostedByFilter = null;
                              _selectedSort = "Relevance";
                            });
                          },
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _fetchLiveProperties,
                          child: ListView.builder(
                            padding: EdgeInsets.all(size.width * 0.04),
                            itemCount: properties.length,
                            itemBuilder: (context, index) {
                              final prop = properties[index];
                              final imageIndex = (index % 5) + 1;
                              final propertyImage = "assets/images/home$imageIndex.jpg";

                              final propertyCode = prop["code"] as String? ?? prop["propertyCode"] as String?;

                              return PropertyCard(
                                title: prop["title"] as String,
                                locality: prop["locality"] as String,
                                price: prop["price"] as String,
                                pricePerSqft: prop["pricePerSqft"] as String,
                                bhk: prop["bhk"] as String,
                                area: prop["area"] as String,
                                postedBy: prop["postedBy"] as String,
                                imageUrl: propertyImage,
                                propertyCode: propertyCode,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => PropertyDetailsScreen(
                                        title: prop["title"] as String,
                                        locality: prop["locality"] as String,
                                        price: prop["price"] as String,
                                        pricePerSqft: prop["pricePerSqft"] as String,
                                        bhk: prop["bhk"] as String,
                                        area: prop["area"] as String,
                                        postedBy: prop["postedBy"] as String,
                                        propertyCode: propertyCode,
                                        initialImageIndex: index % 5,
                                      ),
                                    ),
                                  );
                                },
                                onContactSeller: () {
                                  ContactOwnerSheet.show(
                                    context,
                                    propertyId: int.tryParse(prop["id"]?.toString() ?? ""),
                                    propertyCode: propertyCode,
                                    title: prop["title"] as String,
                                    price: prop["price"] as String,
                                    locality: prop["locality"] as String,
                                    postedBy: prop["postedBy"] as String,
                                    source: "Contact Seller",
                                  );
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilterChip({required String label, VoidCallback? onClear}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
          if (onClear != null) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(10),
              child: const Icon(Icons.close_rounded, size: 14, color: AppColors.primary),
            ),
          ],
        ],
      ),
    );
  }
}

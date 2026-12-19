import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/bank_auction_screen.dart';
import 'package:propertywala_app/features/home/more_services_screen.dart';
import 'package:propertywala_app/features/home/new_projects_screen.dart';
import 'package:propertywala_app/features/home/notifications_screen.dart';
import 'package:propertywala_app/features/home/pro_membership_screen.dart';
import 'package:propertywala_app/features/home/property_list_screen.dart';
import 'package:propertywala_app/features/home/search_city_screen.dart';
import 'package:propertywala_app/features/home/widgets/filter_bottom_sheet.dart';
import 'package:propertywala_app/features/home/widgets/home_components.dart';
import 'package:propertywala_app/features/home/widgets/property_card.dart';
import 'package:propertywala_app/features/post_property/post_property_screen.dart';
import 'package:propertywala_app/features/profile/profile_screen.dart';
import 'package:propertywala_app/features/property/property_details_screen.dart';
import 'package:propertywala_app/features/property/widgets/contact_owner_sheet.dart';
import 'package:propertywala_app/features/saved/saved_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _selectedCity = "Surat";
  String _selectedPropertyCategory = "Residential"; // Residential, Commercial, Plots
  final TextEditingController _homeSearchController = TextEditingController();
  String _homeSearchQuery = "";
  List<Map<String, String>> _dynamicLiveProperties = [];
  bool _isLoadingLive = false;

  @override
  void initState() {
    super.initState();
    _fetchLiveProperties();
  }

  Future<void> _fetchLiveProperties() async {
    setState(() => _isLoadingLive = true);
    try {
      final endpoint = "${ApiConstants.properties}?city=${Uri.encodeComponent(_selectedCity)}";
      final response = await ApiClient.instance.get(endpoint);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<Map<String, String>> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            fetched.add({
              "id": item["id"]?.toString() ?? "",
              "code": item["property_code"]?.toString() ?? "",
              "title": item["title"]?.toString() ?? "Property in $_selectedCity",
              "locality": "${item["locality"] ?? ""}, ${item["city"] ?? _selectedCity}",
              "price": item["price_display"]?.toString() ?? "₹ ${(item["price"] ?? 0)}",
              "pricePerSqft": item["price_per_sqft"]?.toString() ?? "",
              "bhk": item["bhk"]?.toString() ?? item["property_sub_type"]?.toString() ?? "Residential",
              "area": "${item["area_value"] ?? ""} ${item["area_unit"] ?? "Sq.Ft"}",
              "postedBy": item["posted_by_role"]?.toString() ?? "Owner",
              "imageUrl": item["cover_image"]?["image_url"]?.toString() ?? "",
            });
          }
        }
        if (mounted) {
          setState(() {
            _dynamicLiveProperties = fetched;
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

  @override
  void dispose() {
    _homeSearchController.dispose();
    super.dispose();
  }

  final List<Map<String, String>> _residentialProperties = const [
    {
      "code": "032",
      "title": "3 BHK Luxury Apartment in Godrej Woods",
      "locality": "Sector 43, Noida",
      "price": "₹ 1.45 Cr",
      "pricePerSqft": "@ ₹ 8,500/sq.ft",
      "bhk": "3 BHK",
      "area": "1,700 sq.ft",
      "postedBy": "Owner",
    },
    {
      "title": "2 BHK Furnished Flat near Metro Station",
      "locality": "Andheri West, Mumbai",
      "price": "₹ 85 Lakhs",
      "pricePerSqft": "@ ₹ 11,200/sq.ft",
      "bhk": "2 BHK",
      "area": "760 sq.ft",
      "postedBy": "Verified Agent",
    },
    {
      "title": "4 BHK Independent Gated Villa",
      "locality": "Whitefield, Bangalore",
      "price": "₹ 2.80 Cr",
      "pricePerSqft": "@ ₹ 9,300/sq.ft",
      "bhk": "4 BHK",
      "area": "3,000 sq.ft",
      "postedBy": "Builder",
    },
  ];

  final List<Map<String, String>> _commercialProperties = const [
    {
      "title": "Grade-A Corporate Office Space in Business Park",
      "locality": "Prahlad Nagar, Ahmedabad",
      "price": "₹ 1.15 Cr",
      "pricePerSqft": "@ ₹ 9,500/sq.ft",
      "bhk": "Office",
      "area": "1,210 sq.ft",
      "postedBy": "Verified Agent",
    },
    {
      "title": "High-Street Ground Floor Retail Shop",
      "locality": "Adajan, Surat",
      "price": "₹ 95 Lakhs",
      "pricePerSqft": "@ ₹ 19,000/sq.ft",
      "bhk": "Shop",
      "area": "500 sq.ft",
      "postedBy": "Builder",
    },
    {
      "title": "Prime Showroom on Main Arterial Road",
      "locality": "Andheri East, Mumbai",
      "price": "₹ 3.40 Cr",
      "pricePerSqft": "@ ₹ 22,500/sq.ft",
      "bhk": "Showroom",
      "area": "1,510 sq.ft",
      "postedBy": "Owner",
    },
  ];

  final List<Map<String, String>> _plotProperties = const [
    {
      "title": "Gated Society NA Residential Plot",
      "locality": "Dumas Road, Surat",
      "price": "₹ 75 Lakhs",
      "pricePerSqft": "@ ₹ 3,750/sq.ft",
      "bhk": "Plot",
      "area": "2,000 sq.ft",
      "postedBy": "Owner",
    },
    {
      "title": "Commercial Corner Plot on 150 Ft Ring Road",
      "locality": "Kalawad Road, Rajkot",
      "price": "₹ 1.65 Cr",
      "pricePerSqft": "@ ₹ 5,500/sq.ft",
      "bhk": "Plot",
      "area": "3,000 sq.ft",
      "postedBy": "Builder",
    },
    {
      "title": "Highway-Touch Farmhouse Land with Club Access",
      "locality": "Bhadaj, Ahmedabad",
      "price": "₹ 98 Lakhs",
      "pricePerSqft": "@ ₹ 1,960/sq.ft",
      "bhk": "Land",
      "area": "5,000 sq.ft",
      "postedBy": "Verified Agent",
    },
  ];

  List<Map<String, String>> get _displayedProperties {
    final List<Map<String, String>> combined = [];

    // 1. Newly created properties from PropertyStore (immediate visibility)
    final userListings = PropertyStore.instance.listings;
    for (final p in userListings) {
      combined.add({
        "id": p.id,
        "code": "",
        "title": p.title,
        "locality": p.locality,
        "price": p.price,
        "pricePerSqft": "",
        "bhk": p.propertyType,
        "area": "Verified Area",
        "postedBy": p.role,
        "imageUrl": "assets/images/home1.jpg",
      });
    }

    // 2. Dynamic live properties from Backend API
    if (_dynamicLiveProperties.isNotEmpty) {
      combined.addAll(_dynamicLiveProperties);
    } else {
      // 3. Fallback to curated catalog if offline or backend empty
      List<Map<String, String>> baseList;
      if (_selectedPropertyCategory == "Commercial") {
        baseList = _commercialProperties;
      } else if (_selectedPropertyCategory == "Plots / Land") {
        baseList = _plotProperties;
      } else {
        baseList = _residentialProperties;
      }

      final adaptedList = baseList.map((p) {
        final loc = p["locality"] ?? "";
        final parts = loc.split(",");
        final areaName = parts.isNotEmpty ? parts.first.trim() : loc;
        return {
          ...p,
          "locality": "$areaName, $_selectedCity",
        };
      }).toList();

      combined.addAll(adaptedList);
    }

    // 4. Filter by home live search query (area, society, BHK, code e.g. 032)
    if (_homeSearchQuery.trim().isNotEmpty) {
      final q = _homeSearchQuery.toLowerCase().trim();
      return combined.where((p) {
        final title = (p["title"] ?? "").toLowerCase();
        final loc = (p["locality"] ?? "").toLowerCase();
        final bhk = (p["bhk"] ?? "").toLowerCase();
        final code = (p["code"] ?? "").toLowerCase();
        return title.contains(q) || loc.contains(q) || bhk.contains(q) || code.contains(q);
      }).toList();
    }

    return combined;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildCurrentTab(size),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildCurrentTab(Size size) {
    switch (_currentIndex) {
      case 1:
        return const SavedScreen();
      case 3:
        return const ProfileScreen();
      case 0:
      default:
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(size),
          body: _buildHomeFeed(size),
        );
    }
  }

  PreferredSizeWidget _buildAppBar(Size size) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.white,
      title: InkWell(
        onTap: () async {
          final result = await Navigator.push<String>(
            context,
            MaterialPageRoute(
              builder: (context) => SearchCityScreen(initialCity: _selectedCity),
            ),
          );
          if (result != null && result.isNotEmpty) {
            setState(() {
              _selectedCity = result;
            });
            _fetchLiveProperties();
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on, color: AppColors.primary, size: 22),
              const SizedBox(width: 4),
              Text(
                _selectedCity,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: AppColors.textPrimary, size: 20),
            ],
          ),
        ),
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary, size: 24),
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                );
              },
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        // PRO Membership Crown Badge Button
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProMembershipScreen()),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                Icon(Icons.workspace_premium, color: Colors.amber, size: 16),
                SizedBox(width: 4),
                Text(
                  "PRO",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeFeed(Size size) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _fetchLiveProperties,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
          children: [
            // Top Section with Category Toggle & Search Bar
            Container(
              padding: EdgeInsets.fromLTRB(size.width * 0.04, size.height * 0.01, size.width * 0.04, size.height * 0.02),
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Commercial vs Residential vs Plots Toggle
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: ["Residential", "Commercial", "Plots / Land"].map((cat) {
                        final isSelected = _selectedPropertyCategory == cat;
                        return Expanded(
                          child: InkWell(
                            onTap: () => setState(() => _selectedPropertyCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                cat,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Search Bar with Live Filter & Filter Icon
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(size.width * 0.03),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: TextField(
                            controller: _homeSearchController,
                            onChanged: (val) {
                              setState(() {
                                _homeSearchQuery = val;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: "Search in $_selectedCity (e.g. Vesu, 2 BHK, Code)...",
                              hintStyle: TextStyle(
                                fontSize: size.width * 0.033,
                                color: AppColors.textSecondary,
                              ),
                              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                              suffixIcon: _homeSearchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _homeSearchController.clear();
                                        setState(() => _homeSearchQuery = "");
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: size.height * 0.015,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: size.width * 0.025),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(size.width * 0.03),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.tune, color: AppColors.white),
                          tooltip: "Filters",
                          onPressed: () async {
                            final result = await showModalBottomSheet<Map<String, dynamic>>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const FilterBottomSheet(),
                            );
                            if (result != null && mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PropertyListScreen(
                                    title: "${result['bhk'] ?? 'Properties'} in $_selectedCity",
                                    locality: _selectedCity,
                                    category: result['intent'] ?? 'Buy',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: size.height * 0.02),
                  
                  // 5 Action Buttons Row - Fully Modular using QuickActionIconBtn
                  Row(
                    children: [
                      QuickActionIconBtn(
                        icon: Icons.home_work_outlined,
                        label: "Buy",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PropertyListScreen(
                                title: "Buy Properties in $_selectedCity",
                                category: "Buy",
                                locality: _selectedCity,
                              ),
                            ),
                          );
                        },
                      ),
                      QuickActionIconBtn(
                        icon: Icons.key_outlined,
                        label: "Rent",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PropertyListScreen(
                                title: "Rental Properties in $_selectedCity",
                                category: "Rent",
                                locality: _selectedCity,
                              ),
                            ),
                          );
                        },
                      ),
                      QuickActionIconBtn(
                        icon: Icons.sell_outlined,
                        label: "Sell",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PostPropertyScreen()),
                          );
                        },
                      ),
                      QuickActionIconBtn(
                        icon: Icons.gavel_outlined,
                        label: "Bank\nAuction",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const BankAuctionScreen()),
                          );
                        },
                      ),
                      QuickActionIconBtn(
                        icon: Icons.grid_view_outlined,
                        label: "More",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const MoreServicesScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            SizedBox(height: size.height * 0.02),

            // New Projects & Mega Launches Showcase Banner
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              child: PromoFeatureBanner(
                badgeText: "New Projects & Launches",
                title: "Direct Developer Pricing",
                subtitle: "Explore RERA verified luxury townships with zero brokerage & launch discounts.",
                icon: Icons.apartment,
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF0284C7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NewProjectsScreen()),
                  );
                },
              ),
            ),

            SizedBox(height: size.height * 0.025),

            // Section Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Featured Properties",
                    style: TextStyle(
                      fontSize: size.width * 0.048,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PropertyListScreen(
                            title: "All Verified $_selectedPropertyCategory Properties",
                            category: "All",
                          ),
                        ),
                      );
                    },
                    child: const Text("See All"),
                  ),
                ],
              ),
            ),

            SizedBox(height: size.height * 0.01),

            // Feed of Property Cards with Sequential Images
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
              child: Column(
                children: _displayedProperties.asMap().entries.map((entry) {
                  final index = entry.key;
                  final prop = entry.value;
                  final imageIndex = (index % 5) + 1;
                  final propertyImage = "assets/images/home$imageIndex.jpg";

                  final propertyCode = prop["code"] ?? prop["propertyCode"];

                  return PropertyCard(
                    title: prop["title"]!,
                    locality: prop["locality"]!,
                    price: prop["price"]!,
                    pricePerSqft: prop["pricePerSqft"]!,
                    bhk: prop["bhk"]!,
                    area: prop["area"]!,
                    postedBy: prop["postedBy"]!,
                    imageUrl: propertyImage,
                    propertyCode: propertyCode,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PropertyDetailsScreen(
                            title: prop["title"]!,
                            locality: prop["locality"]!,
                            price: prop["price"]!,
                            pricePerSqft: prop["pricePerSqft"]!,
                            bhk: prop["bhk"]!,
                            area: prop["area"]!,
                            postedBy: prop["postedBy"]!,
                            propertyCode: propertyCode,
                            initialImageIndex: index % 5,
                          ),
                        ),
                      );
                    },
                    onContactSeller: () {
                      ContactOwnerSheet.show(
                        context,
                        propertyId: int.tryParse(prop["id"] ?? ""),
                        propertyCode: propertyCode,
                        title: prop["title"]!,
                        price: prop["price"]!,
                        locality: prop["locality"]!,
                        postedBy: prop["postedBy"]!,
                        source: "Contact Seller",
                      );
                    },
                  );
                }).toList(),
              ),
            ),

            SizedBox(height: size.height * 0.02),
          ],
        ),
      ),
      ),
    );
  }


  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == 2) {
          // Post Property Tab
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostPropertyScreen()),
          );
        } else {
          setState(() {
            _currentIndex = index;
          });
        }
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Saved"),
        BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: "Sell"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
      ],
    );
  }
}

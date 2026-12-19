import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/bank_auction_details_screen.dart';

class BankAuctionScreen extends StatefulWidget {
  const BankAuctionScreen({super.key});

  @override
  State<BankAuctionScreen> createState() => _BankAuctionScreenState();
}

class _BankAuctionScreenState extends State<BankAuctionScreen> {
  String _selectedCategory = "All"; // All, Properties, Cars, Other Vehicles
  String _selectedBank = "All Banks";
  List<Map<String, String>> _dynamicLiveAuctions = [];
  bool _isLoadingLive = false;

  @override
  void initState() {
    super.initState();
    _fetchLiveAuctions();
  }

  Future<void> _fetchLiveAuctions() async {
    setState(() => _isLoadingLive = true);
    try {
      final response = await ApiClient.instance.get(ApiConstants.bankAuctions);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<Map<String, String>> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final isVehicle = item["asset_type"] == "Vehicle";
            final subType = (item["property_sub_type"] ?? item["vehicle_category"] ?? "").toString().toLowerCase();
            final isCar = isVehicle && (subType.contains("car") || subType.contains("suv"));
            final itemType = !isVehicle ? "Property" : (isCar ? "Car" : "Other Vehicles");

            fetched.add({
              "id": item["id"]?.toString() ?? "",
              "code": item["property_code"]?.toString() ?? "",
              "title": item["title"]?.toString() ?? "Bank Auction Asset",
              "bank": item["bank_name"]?.toString() ?? "Bank Auction",
              "type": itemType,
              "category": isVehicle ? (item["vehicle_category"]?.toString() ?? "Seized Vehicle") : "Auction Property",
              "locality": "${item["locality"] ?? ""}, ${item["city"] ?? ""}",
              "reservePrice": item["price_display"]?.toString() ?? "₹ ${(item["price"] ?? item["reserve_price"] ?? 0)}",
              "marketPrice": "Market Valuation Pending",
              "auctionDate": item["auction_date"]?.toString() ?? "Upcoming",
              "emdAmount": item["emd_amount"] != null ? "₹ ${item["emd_amount"]}" : "10% of Reserve Price",
              "vehicleModel": isVehicle ? (item["vehicle_model"]?.toString() ?? "Verified Inspection Complete") : "",
              "image": item["cover_image"]?["image_url"]?.toString() ?? "assets/images/home1.jpg",
              "noticePdfUrl": item["notice_pdf_url"]?.toString() ?? "",
            });
          }
        }

        if (mounted) {
          setState(() {
            _dynamicLiveAuctions = fetched;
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

  final List<String> _bankFilters = [
    "All Banks",
    "SBI",
    "HDFC Bank",
    "ICICI Bank",
    "Axis Bank",
    "Kotak Bank",
    "Canara Bank",
    "BOB",
    "PNB",
  ];

  final List<Map<String, String>> _auctionProperties = [
    {
      "title": "3 BHK Luxury Apartment - Bank Auction",
      "bank": "SBI Bank",
      "type": "Property",
      "category": "Residential Flat",
      "locality": "Hiranandani Gardens, Powai, Mumbai",
      "reservePrice": "₹ 1.85 Cr",
      "marketPrice": "₹ 2.40 Cr",
      "auctionDate": "18 Oct 2026",
      "emdAmount": "₹ 18.5 Lakhs",
      "image": "assets/images/home1.jpg",
    },
    {
      "title": "Toyota Fortuner 4x4 AT - Bank Seized Vehicle",
      "bank": "HDFC Bank",
      "type": "Car",
      "category": "Car / SUV",
      "locality": "Bank Yard, Vesu, Surat, Gujarat",
      "reservePrice": "₹ 14.50 Lakhs",
      "marketPrice": "₹ 26.00 Lakhs",
      "auctionDate": "20 Oct 2026",
      "emdAmount": "₹ 1.45 Lakhs",
      "vehicleModel": "2021 Model • Diesel • 42,000 KM",
      "image": "assets/images/home5.jpg",
    },
    {
      "title": "Royal Enfield Classic 350 - Bank Seized Bike",
      "bank": "SBI Bank",
      "type": "Other Vehicles",
      "category": "Two Wheeler / Bike",
      "locality": "SBI Stressed Assets Recovery Branch, Pune",
      "reservePrice": "₹ 75,000",
      "marketPrice": "₹ 1.65 Lakhs",
      "auctionDate": "21 Oct 2026",
      "emdAmount": "₹ 8,000",
      "vehicleModel": "2022 Model • Stealth Black • 14,000 KM",
      "image": "assets/images/home2.jpg",
    },
    {
      "title": "Commercial Office Space - SARFAESI Auction",
      "bank": "HDFC Bank",
      "type": "Property",
      "category": "Commercial Office",
      "locality": "Netaji Subhash Place, Delhi",
      "reservePrice": "₹ 95 Lakhs",
      "marketPrice": "₹ 1.30 Cr",
      "auctionDate": "22 Oct 2026",
      "emdAmount": "₹ 9.5 Lakhs",
      "image": "assets/images/home2.jpg",
    },
    {
      "title": "Hyundai Creta SX (O) Turbo - Bank Repossessed",
      "bank": "ICICI Bank",
      "type": "Car",
      "category": "Car / SUV",
      "locality": "Secured Stockyard, SG Highway, Ahmedabad",
      "reservePrice": "₹ 7.20 Lakhs",
      "marketPrice": "₹ 12.80 Lakhs",
      "auctionDate": "24 Oct 2026",
      "emdAmount": "₹ 72,000",
      "vehicleModel": "2022 Model • Petrol Auto • 28,000 KM",
      "image": "assets/images/home4.jpg",
    },
    {
      "title": "Yamaha R15 V4 Racing Blue - Loan Default Recovery",
      "bank": "HDFC Bank",
      "type": "Other Vehicles",
      "category": "Two Wheeler / Sports Bike",
      "locality": "HDFC Recovery Warehouse, Adajan, Surat",
      "reservePrice": "₹ 68,000",
      "marketPrice": "₹ 1.55 Lakhs",
      "auctionDate": "24 Oct 2026",
      "emdAmount": "₹ 7,000",
      "vehicleModel": "2023 Model • Dual ABS • 8,500 KM",
      "image": "assets/images/home3.jpg",
    },
    {
      "title": "Tata Prima 2830.K Heavy Tipper Truck - Seized Commercial",
      "bank": "BOB",
      "type": "Other Vehicles",
      "category": "Commercial Truck / Heavy Vehicle",
      "locality": "BOB Seized Asset Yard, Transport Nagar, Surat",
      "reservePrice": "₹ 12.50 Lakhs",
      "marketPrice": "₹ 24.00 Lakhs",
      "auctionDate": "25 Oct 2026",
      "emdAmount": "₹ 1.25 Lakhs",
      "vehicleModel": "2021 Model • Diesel Heavy Truck • 68,000 KM",
      "image": "assets/images/home1.jpg",
    },
    {
      "title": "Honda Activa 6G DLX - Repossessed Scooter",
      "bank": "Axis Bank",
      "type": "Other Vehicles",
      "category": "Two Wheeler / Scooter",
      "locality": "Axis Bank Seized Yard, Ring Road, Surat",
      "reservePrice": "₹ 38,000",
      "marketPrice": "₹ 82,000",
      "auctionDate": "26 Oct 2026",
      "emdAmount": "₹ 3,800",
      "vehicleModel": "2023 Model • Pearl White • 6,200 KM",
      "image": "assets/images/home4.jpg",
    },
    {
      "title": "4 BHK Independent Villa - Distressed Sale",
      "bank": "ICICI Bank",
      "type": "Property",
      "category": "Residential Villa",
      "locality": "Jubilee Hills, Hyderabad",
      "reservePrice": "₹ 3.10 Cr",
      "marketPrice": "₹ 4.20 Cr",
      "auctionDate": "25 Oct 2026",
      "emdAmount": "₹ 31.0 Lakhs",
      "image": "assets/images/home3.jpg",
    },
    {
      "title": "KTM Duke 390 ABS - Bank Auction",
      "bank": "ICICI Bank",
      "type": "Other Vehicles",
      "category": "Two Wheeler / Bike",
      "locality": "Stockyard Yard-4, Sarkhej, Ahmedabad",
      "reservePrice": "₹ 1.10 Lakhs",
      "marketPrice": "₹ 2.45 Lakhs",
      "auctionDate": "26 Oct 2026",
      "emdAmount": "₹ 11,000",
      "vehicleModel": "2022 Model • Orange • 11,200 KM",
      "image": "assets/images/home5.jpg",
    },
    {
      "title": "Tata Nexon EV Max - Bank Seized Electric Car",
      "bank": "SBI Bank",
      "type": "Car",
      "category": "Car / EV",
      "locality": "SBI Stressed Assets Recovery Branch, Pune",
      "reservePrice": "₹ 6.80 Lakhs",
      "marketPrice": "₹ 11.50 Lakhs",
      "auctionDate": "28 Oct 2026",
      "emdAmount": "₹ 68,000",
      "vehicleModel": "2023 Model • Electric EV • 19,000 KM",
      "image": "assets/images/home1.jpg",
    },
    {
      "title": "3 BHK Luxury Tenament - Bank Sealed",
      "bank": "Axis Bank",
      "type": "Property",
      "category": "Tenament / Row House",
      "locality": "Pal Gam, Adajan, Surat",
      "reservePrice": "₹ 78.00 Lakhs",
      "marketPrice": "₹ 1.15 Cr",
      "auctionDate": "29 Oct 2026",
      "emdAmount": "₹ 7.80 Lakhs",
      "image": "assets/images/home4.jpg",
    },
    {
      "title": "Mahindra Scorpio-N Z8 Diesel - Bank Repossessed",
      "bank": "Kotak Bank",
      "type": "Car",
      "category": "Car / SUV",
      "locality": "Kotak Secured Yard, SG Highway, Ahmedabad",
      "reservePrice": "₹ 11.80 Lakhs",
      "marketPrice": "₹ 19.50 Lakhs",
      "auctionDate": "30 Oct 2026",
      "emdAmount": "₹ 1.18 Lakhs",
      "vehicleModel": "2023 Model • Diesel Auto • 22,000 KM",
      "image": "assets/images/home2.jpg",
    },
    {
      "title": "Commercial Industrial Plot - SARFAESI Auction",
      "bank": "Canara Bank",
      "type": "Property",
      "category": "Industrial Land",
      "locality": "GIDC Sachin, Surat",
      "reservePrice": "₹ 1.45 Cr",
      "marketPrice": "₹ 2.20 Cr",
      "auctionDate": "02 Nov 2026",
      "emdAmount": "₹ 14.50 Lakhs",
      "image": "assets/images/home3.jpg",
    },
    {
      "title": "Honda CB350 H'ness - Loan Recovery Auction",
      "bank": "Axis Bank",
      "type": "Other Vehicles",
      "category": "Two Wheeler / Bike",
      "locality": "Axis Bank Loan Collection Yard, Surat",
      "reservePrice": "₹ 82,000",
      "marketPrice": "₹ 1.80 Lakhs",
      "auctionDate": "04 Nov 2026",
      "emdAmount": "₹ 8,200",
      "vehicleModel": "2022 Model • Matte Black • 11,500 KM",
      "image": "assets/images/home5.jpg",
    },
  ];

  List<Map<String, String>> _getLiveAndMockAuctions() {
    final List<Map<String, String>> allList = [];

    // 1. Live auctions from Backend API
    if (_dynamicLiveAuctions.isNotEmpty) {
      allList.addAll(_dynamicLiveAuctions);
    }

    // 2. Mock curated auctions as baseline / fallback
    allList.addAll(_auctionProperties);

    // 3. Merge dynamic listings posted by Bankers from PropertyStore
    for (final prop in PropertyStore.instance.listings) {
      if (prop.role == "Banker") {
        final isVehicle = prop.propertyType == "Bank Auction Vehicle";
        final isCar = isVehicle && (prop.title.contains("Car") || prop.title.contains("SUV") || prop.title.contains("Fortuner") || prop.title.contains("Creta"));
        final itemType = !isVehicle ? "Property" : (isCar ? "Car" : "Other Vehicles");

        allList.insert(0, {
          "title": prop.title,
          "bank": "${prop.bankName ?? 'Bank'} Seized",
          "type": itemType,
          "category": isVehicle ? "Seized Vehicle" : "Auction Property",
          "locality": prop.locality,
          "reservePrice": prop.price,
          "marketPrice": "Market Valuation Pending",
          "auctionDate": "Upcoming",
          "emdAmount": "10% of Reserve Price",
          "vehicleModel": isVehicle ? "Verified Inspection Complete" : "",
          "image": "assets/images/home1.jpg",
        });
      }
    }
    return allList;
  }

  List<Map<String, String>> get _filteredAuctions {
    final list = _getLiveAndMockAuctions();
    return list.where((item) {
      final matchesCategory = _selectedCategory == "All" ||
          (_selectedCategory == "Properties" && item["type"] == "Property") ||
          (_selectedCategory == "Cars" && item["type"] == "Car") ||
          (_selectedCategory == "Other Vehicles" && item["type"] == "Other Vehicles");

      final matchesBank = _selectedBank == "All Banks" ||
          (item["bank"]?.toLowerCase().contains(_selectedBank.toLowerCase()) ?? false);

      return matchesCategory && matchesBank;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final displayList = _filteredAuctions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Bank Auctions"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Modern Sleek Filter Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              ),
              child: Column(
                children: [
                  // Category Segment (Properties vs Cars vs Other Vehicles)
                  Row(
                    children: [
                      _buildCategoryTab("All", Icons.apps_rounded, "All"),
                      const SizedBox(width: 6),
                      _buildCategoryTab("Properties", Icons.apartment_rounded, "Properties"),
                      const SizedBox(width: 6),
                      _buildCategoryTab("Cars", Icons.directions_car_rounded, "Cars"),
                      const SizedBox(width: 6),
                      _buildCategoryTab("Other Vehicles", Icons.two_wheeler_rounded, "Other"),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Bank Filters Horizontal List
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _bankFilters.length,
                      itemBuilder: (context, index) {
                        final bank = _bankFilters[index];
                        final isSelected = _selectedBank == bank;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            showCheckmark: false,
                            label: Text(bank),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.background,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: isSelected ? AppColors.primary : Colors.grey.shade300,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            onSelected: (val) {
                              setState(() => _selectedBank = bank);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Auction Items List
            Expanded(
              child: displayList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 48, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 8),
                          const Text(
                            "No bank auction listings found for this filter.",
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _fetchLiveAuctions,
                      child: ListView.builder(
                      padding: EdgeInsets.all(size.width * 0.04),
                      itemCount: displayList.length,
                      itemBuilder: (context, index) {
                        final item = displayList[index];
                  return InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BankAuctionDetailsScreen(auctionData: item),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                    child: Container(
                      margin: EdgeInsets.only(bottom: size.height * 0.02),
                      padding: EdgeInsets.all(size.width * 0.04),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(size.width * 0.03),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bank Tag & Auction Date
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item["bank"]!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.timer_outlined, size: 14, color: AppColors.error),
                                  const SizedBox(width: 4),
                                  Text(
                                    "Auction: ${item["auctionDate"]}",
                                    style: const TextStyle(
                                      color: AppColors.error,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),

                          SizedBox(height: size.height * 0.015),

                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: (item["type"] == "Car" || item["type"] == "Bike")
                                      ? Colors.blueGrey.withValues(alpha: 0.12)
                                      : AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item["category"] ?? ((item["type"] == "Car" || item["type"] == "Bike") ? item["type"]! : "Bank Sealed Property"),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: (item["type"] == "Car" || item["type"] == "Bike") ? Colors.blueGrey.shade800 : AppColors.primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  item["title"]!,
                                  style: TextStyle(
                                    fontSize: size.width * 0.038,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (item["vehicleModel"] != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.directions_car, size: 14, color: Colors.blueGrey),
                                const SizedBox(width: 4),
                                Text(
                                  item["vehicleModel"]!,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blueGrey),
                                ),
                              ],
                            ),
                          ],

                          SizedBox(height: size.height * 0.005),

                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  item["locality"]!,
                                  style: TextStyle(
                                    fontSize: size.width * 0.033,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: size.height * 0.015),
                          const Divider(height: 1, color: AppColors.divider),
                          SizedBox(height: size.height * 0.015),

                          // Prices Comparison
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Reserve Price",
                                      style: TextStyle(
                                        fontSize: size.width * 0.03,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      item["reservePrice"]!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: size.width * 0.044,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "Est. Market Value",
                                      style: TextStyle(
                                        fontSize: size.width * 0.03,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      item["marketPrice"]!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: size.width * 0.035,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.lineThrough,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: size.height * 0.015),

                          // Download Notice CTA
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BankAuctionDetailsScreen(auctionData: item),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.picture_as_pdf, size: 16),
                              label: Text(
                                (item["type"] == "Car" || item["type"] == "Bike" || item["type"] == "Vehicle")
                                    ? "View Vehicle Details & Auction Notice"
                                    : "View Details & Download Notice",
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (item["type"] == "Car" || item["type"] == "Bike" || item["type"] == "Vehicle")
                                    ? const Color(0xFF1E293B)
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

  Widget _buildCategoryTab(String categoryKey, IconData icon, String label) {
    final isSelected = _selectedCategory == categoryKey;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCategory = categoryKey;
          });
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.grey.shade300,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

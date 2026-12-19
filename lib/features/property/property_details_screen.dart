import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/saved_store.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';
import 'package:propertywala_app/features/property/gallery_view_screen.dart';
import 'package:propertywala_app/features/property/widgets/contact_owner_sheet.dart';
import 'package:propertywala_app/features/property/widgets/share_property_sheet.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String title;
  final String locality;
  final String price;
  final String pricePerSqft;
  final String bhk;
  final String area;
  final String postedBy;
  final String? propertyCode;
  final int initialImageIndex;

  const PropertyDetailsScreen({
    super.key,
    required this.title,
    required this.locality,
    required this.price,
    required this.pricePerSqft,
    required this.bhk,
    required this.area,
    required this.postedBy,
    this.propertyCode,
    this.initialImageIndex = 0,
  });

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  late final PageController _heroPageController;
  late int _currentImageIndex;

  @override
  void initState() {
    super.initState();
    _currentImageIndex = widget.initialImageIndex % 5;
    _heroPageController = PageController(initialPage: _currentImageIndex);
  }

  @override
  void dispose() {
    _heroPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Hero Image Carousel Stack
                    _buildImageHero(size),

                    Padding(
                      padding: EdgeInsets.all(size.width * 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Price & BHK Row with Seller Badge
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                              boxShadow: AppColors.softShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            widget.price,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            widget.pricePerSqft,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Wrap(
                                      alignment: WrapAlignment.end,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        if (widget.propertyCode != null && widget.propertyCode!.isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1E293B),
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: Colors.amber.shade400, width: 1),
                                            ),
                                            child: Text(
                                              "#${widget.propertyCode}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFFBBF24),
                                              ),
                                            ),
                                          ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            widget.bhk,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const Divider(height: 20, color: AppColors.divider),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Colors.green.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.person, color: Colors.green, size: 16),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Posted by: ${widget.postedBy.toUpperCase()}",
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.verified_user, color: AppColors.primary, size: 16),
                                    const SizedBox(width: 4),
                                    const Text(
                                      "Verified Listing",
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Title & Address
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: AppColors.primary, size: 16),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  widget.locality,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Key Specs Grid (Area, Facing, Age, Floor)
                          const SectionHeader(title: "Property Highlights"),
                          const SizedBox(height: 10),
                          _buildHighlightsGrid(size),

                          const SizedBox(height: 22),

                          // Amenities Grid
                          const SectionHeader(title: "Amenities & Facilities"),
                          const SizedBox(height: 10),
                          _buildAmenitiesGrid(size),

                          SizedBox(height: size.height * 0.03),

                          // Report Listing Action
                          Center(
                            child: TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    title: const Text("Report this Listing"),
                                    content: const Text(
                                      "Is this property already sold, fraudulent, or showing incorrect pricing?",
                                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Cancel"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          ToastService.success(
                                            "Listing reported for audit review. Thank you!",
                                            context: context,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.error,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text("Submit Report"),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.flag_outlined, size: 16, color: AppColors.textSecondary),
                              label: const Text(
                                "Report Fraud or Incorrect Details",
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ),
                          ),

                          SizedBox(height: size.height * 0.02),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Sticky Contact Footer Bar
            _buildStickyContactFooter(size),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHero(Size size) {
    final imageList = List.generate(5, (i) => "assets/images/home${i + 1}.jpg");

    return Stack(
      children: [
        SizedBox(
          height: size.height * 0.35,
          width: double.infinity,
          child: PageView.builder(
            controller: _heroPageController,
            onPageChanged: (index) => setState(() => _currentImageIndex = index),
            itemCount: imageList.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GalleryViewScreen(
                        propertyTitle: widget.title,
                        initialIndex: _currentImageIndex,
                      ),
                    ),
                  );
                },
                child: Image.asset(
                  imageList[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.primary,
                    child: const Center(
                      child: Icon(Icons.apartment_rounded, size: 64, color: Colors.white54),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Gradient overlay at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Container(
              height: 70,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Colors.black87],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
        ),

        // Photo Index Indicator Pill (e.g. 1/5 Photos)
        Positioned(
          bottom: 14,
          right: 14,
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GalleryViewScreen(
                    propertyTitle: widget.title,
                    initialIndex: _currentImageIndex,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.photo_library_outlined, color: Colors.amber, size: 14),
                  const SizedBox(width: 5),
                  Text(
                    "${_currentImageIndex + 1} / ${imageList.length}",
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Swipe Dots Indicator in Center
        Positioned(
          bottom: 18,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(imageList.length, (i) {
              final isCurrent = _currentImageIndex == i;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isCurrent ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isCurrent ? Colors.white : Colors.white54,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ),

        // Verified Badge on Hero
        Positioned(
          bottom: 14,
          left: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text(
                  "100% VERIFIED",
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),

        // Back Button
        Positioned(
          top: 16,
          left: 16,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),

        // Action Icons (Favorite & Share)
        Positioned(
          top: 16,
          right: 16,
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.share, color: AppColors.textPrimary),
                  onPressed: () {
                    SharePropertySheet.show(
                      context,
                      title: widget.title,
                      price: widget.price,
                      locality: widget.locality,
                      bhk: widget.bhk,
                      area: widget.area,
                      postedBy: widget.postedBy,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<List<SavedPropertyItem>>(
                valueListenable: SavedStore.instance.savedNotifier,
                builder: (context, _, child) {
                  final isSavedNow = SavedStore.instance.isSaved(widget.title);
                  return CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: Icon(
                        isSavedNow ? Icons.favorite : Icons.favorite_border,
                        color: isSavedNow ? Colors.red : AppColors.textPrimary,
                      ),
                      onPressed: () {
                        SavedStore.instance.toggleSave(
                          title: widget.title,
                          locality: widget.locality,
                          price: widget.price,
                          pricePerSqft: widget.pricePerSqft,
                          bhk: widget.bhk,
                          area: widget.area,
                          postedBy: widget.postedBy,
                          imageIndex: widget.initialImageIndex,
                        );
                        if (!isSavedNow) {
                          ToastService.success(
                            "Saved to your Shortlists!",
                            context: context,
                          );
                        } else {
                          ToastService.info(
                            "Removed from Shortlists",
                            context: context,
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }


  Widget _buildHighlightsGrid(Size size) {
    final items = [
      {"icon": Icons.square_foot, "label": "Super Area", "value": widget.area},
      {"icon": Icons.compass_calibration, "label": "Facing", "value": "East (Vastu)"},
      {"icon": Icons.stairs, "label": "Floor", "value": "7th of 14 Floors"},
      {"icon": Icons.history, "label": "Age", "value": "0-1 Years"},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Icon(item["icon"] as IconData, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item["label"] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item["value"] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }


  Widget _buildAmenitiesGrid(Size size) {
    final amenities = [
      {"icon": Icons.local_parking, "name": "Covered Parking"},
      {"icon": Icons.fitness_center, "name": "Gymnasium"},
      {"icon": Icons.pool, "name": "Swimming Pool"},
      {"icon": Icons.shield, "name": "24/7 Security"},
      {"icon": Icons.bolt, "name": "100% Power Backup"},
      {"icon": Icons.ev_station, "name": "EV Charging Point"},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 10,
          children: amenities.map((a) {
            return Container(
              width: itemWidth,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Icon(a["icon"] as IconData, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      a["name"] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }




  Widget _buildStickyContactFooter(Size size) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -3)),
        ],
      ),
      child: Row(
        children: [
          // "I'm Interested" Button (Clean, Outlined)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                ContactOwnerSheet.show(
                  context,
                  propertyCode: widget.propertyCode,
                  title: widget.title,
                  locality: widget.locality,
                  price: widget.price,
                  postedBy: widget.postedBy,
                  source: "Interested",
                );
              },
              icon: const Icon(Icons.thumb_up_alt_outlined, size: 18, color: AppColors.primary),
              label: const Text(
                "I'm Interested",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                backgroundColor: AppColors.primary.withValues(alpha: 0.05),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // "Contact Seller" Button (Primary Solid & Distinct)
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                ContactOwnerSheet.show(
                  context,
                  propertyCode: widget.propertyCode,
                  title: widget.title,
                  locality: widget.locality,
                  price: widget.price,
                  postedBy: widget.postedBy,
                  source: "Contact Seller",
                );
              },
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text(
                "Contact Seller",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/saved_store.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class PropertyCard extends StatefulWidget {
  final String title;
  final String locality;
  final String price;
  final String pricePerSqft;
  final String bhk;
  final String area;
  final String postedBy;
  final bool isVerified;
  final bool isSaved;
  final String? propertyCode;
  final String? imageUrl;
  final VoidCallback? onSaveToggle;
  final VoidCallback? onTap;
  final VoidCallback? onContactSeller;

  const PropertyCard({
    super.key,
    required this.title,
    required this.locality,
    required this.price,
    required this.pricePerSqft,
    required this.bhk,
    required this.area,
    required this.postedBy,
    this.isVerified = true,
    this.isSaved = false,
    this.propertyCode,
    this.imageUrl,
    this.onSaveToggle,
    this.onTap,
    this.onContactSeller,
  });

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return InkWell(
      onTap: widget.onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: size.height * 0.02),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(size.width * 0.04),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack Container with Badges
            Stack(
              children: [
                // Image Box with Asset or Network Image support
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(size.width * 0.04),
                  ),
                  child: Container(
                    height: size.height * 0.22,
                    width: double.infinity,
                    color: AppColors.primaryLight.withValues(alpha: 0.15),
                    child: Builder(
                      builder: (context) {
                        final imgUrl = widget.imageUrl;
                        final isNetwork = imgUrl != null &&
                            (imgUrl.startsWith("http://") || imgUrl.startsWith("https://"));

                        Widget buildFallback() {
                          return Center(
                            child: Icon(
                              Icons.home_work_rounded,
                              size: size.width * 0.15,
                              color: AppColors.primary.withValues(alpha: 0.4),
                            ),
                          );
                        }

                        if (isNetwork) {
                          return Image.network(
                            imgUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => buildFallback(),
                          );
                        }

                        return Image.asset(
                          imgUrl ?? "assets/images/home1.jpg",
                          fit: BoxFit.cover,
                          cacheWidth: 800,
                          errorBuilder: (context, error, stackTrace) => buildFallback(),
                        );
                      },
                    ),
                  ),
                ),

                // Top Left Badges
                Positioned(
                  top: 12,
                  left: 12,
                  child: Row(
                    children: [
                      if (widget.isVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.verified, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text(
                                "VERIFIED",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (widget.propertyCode != null && widget.propertyCode!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.amber.shade400, width: 1),
                          ),
                          child: Text(
                            "#${widget.propertyCode}",
                            style: const TextStyle(
                              color: Color(0xFFFBBF24),
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.postedBy.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Top Right Save Heart Button
                Positioned(
                  top: 12,
                  right: 12,
                  child: ValueListenableBuilder<List<SavedPropertyItem>>(
                    valueListenable: SavedStore.instance.savedNotifier,
                    builder: (context, _, child) {
                      final isSavedNow = SavedStore.instance.isSaved(widget.title);
                      return InkWell(
                        onTap: () {
                          SavedStore.instance.toggleSave(
                            title: widget.title,
                            locality: widget.locality,
                            price: widget.price,
                            pricePerSqft: widget.pricePerSqft,
                            bhk: widget.bhk,
                            area: widget.area,
                            postedBy: widget.postedBy,
                          );
                          ToastService.success(
                            isSavedNow ? "Removed from Shortlists" : "Saved to Shortlists!",
                            context: context,
                          );
                          widget.onSaveToggle?.call();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSavedNow ? Icons.favorite : Icons.favorite_border,
                            color: isSavedNow ? Colors.red : AppColors.textSecondary,
                            size: 18,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Card Body Info
            Padding(
              padding: EdgeInsets.all(size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price and Title Row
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
                              style: TextStyle(
                                fontSize: size.width * 0.055,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              widget.pricePerSqft,
                              style: TextStyle(
                                fontSize: size.width * 0.03,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.bhk,
                          style: TextStyle(
                            fontSize: size.width * 0.035,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      )
                    ],
                  ),

                  SizedBox(height: size.height * 0.012),

                  // Property Name / Society
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: size.width * 0.04,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  SizedBox(height: size.height * 0.005),

                  // Locality
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          widget.locality,
                          overflow: TextOverflow.ellipsis,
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

                  // Action Buttons (Modern & Compliant)
                  Row(
                    children: [
                      // View Details / Inquire Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onTap,
                          icon: const Icon(Icons.info_outline, size: 16),
                          label: const Text("View Details"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: size.width * 0.03),
                      // Contact Seller Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: widget.onContactSeller ?? widget.onTap,
                          icon: const Icon(Icons.touch_app_outlined, size: 16),
                          label: const Text("Contact Seller"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

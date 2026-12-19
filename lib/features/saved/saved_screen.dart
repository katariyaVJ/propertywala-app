import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/saved_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';
import 'package:propertywala_app/features/home/property_list_screen.dart';
import 'package:propertywala_app/features/property/property_details_screen.dart';
import 'package:propertywala_app/features/property/widgets/contact_owner_sheet.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  String _selectedFilter = "All"; // "All", "Buy", "Rent"

  @override
  void initState() {
    super.initState();
    SavedStore.instance.syncSavedFromBackend();
  }

  void _removeProperty(String id, String title) {
    SavedStore.instance.removeById(id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Removed '$title' from saved"),
        backgroundColor: AppColors.textPrimary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _openDetails(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyDetailsScreen(
          title: item["title"] as String,
          locality: item["locality"] as String,
          price: item["price"] as String,
          pricePerSqft: item["pricePerSqft"] as String,
          bhk: item["bhk"] as String,
          area: item["area"] as String,
          postedBy: item["postedBy"] as String,
          initialImageIndex: (item["imageIndex"] as int? ?? 0),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count) {
    final isSelected = _selectedFilter == label;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = label),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          "$label ($count)",
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildModernSavedCard(Map<String, dynamic> item, int originalIndex) {
    final imageIndex = (item["imageIndex"] as int? ?? 0) % 5;
    final isBuy = item["type"] == "Buy";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openDetails(item),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Image Banner with Badges & Remove Heart
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: Image.asset(
                    "assets/images/home${imageIndex + 1}.jpg",
                    height: 145,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    cacheWidth: 800,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 145,
                      color: AppColors.primary.withValues(alpha: 0.08),
                      child: const Center(
                        child: Icon(Icons.apartment_rounded, size: 48, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),

                // Top Left Badges (Buy/Rent & Posted By)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: isBuy ? AppColors.primary : const Color(0xFF0284C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          (item["type"] as String).toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          (item["postedBy"] as String).toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                // Top Right Remove Button (Filled Red Heart)
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () => _removeProperty(item["id"] as String, item["title"] as String),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.favorite, color: Colors.red, size: 18),
                    ),
                  ),
                ),
              ],
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price & BHK Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item["price"] as String,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            item["pricePerSqft"] as String,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item["bhk"] as String,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Property Title
                  Text(
                    item["title"] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Locality & Area
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          "${item["locality"]} • ${item["area"]}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 12),

                  // Bottom Action Buttons: View Details & Contact Seller
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _openDetails(item),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text(
                            "View Details",
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            ContactOwnerSheet.show(
                              context,
                              title: item["title"] as String,
                              price: item["price"] as String,
                              locality: item["locality"] as String,
                              postedBy: item["postedBy"] as String,
                              source: "Contact Seller",
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text(
                            "Contact Seller",
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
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

  Widget _buildEmptyState() {
    return Center(
      child: EmptyStateView(
        icon: Icons.favorite_border,
        title: "No Saved Properties Yet",
        subtitle: "When you browse Buy or Rent properties, tap the heart icon to save them here for quick access.",
        buttonText: "Explore Properties",
        onButtonPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PropertyListScreen(title: "Explore Properties"),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<SavedPropertyItem>>(
      valueListenable: SavedStore.instance.savedNotifier,
      builder: (context, savedItems, _) {
        final savedMaps = savedItems.map((e) => e.toMap()).toList();
        final displayList = _selectedFilter == "All"
            ? savedMaps
            : savedMaps.where((item) => item["type"] == _selectedFilter).toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text("Saved Properties"),
            centerTitle: true,
            actions: [
              if (savedMaps.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${savedMaps.length} Saved",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: savedMaps.isEmpty
                ? _buildEmptyState()
                : Column(
                    children: [
                      // Filter Chips Bar (All, Buy, Rent)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          border: Border(bottom: BorderSide(color: AppColors.divider)),
                        ),
                        child: Row(
                          children: [
                            _buildFilterChip("All", savedMaps.length),
                            const SizedBox(width: 8),
                            _buildFilterChip("Buy", savedMaps.where((p) => p["type"] == "Buy").length),
                            const SizedBox(width: 8),
                            _buildFilterChip("Rent", savedMaps.where((p) => p["type"] == "Rent").length),
                          ],
                        ),
                      ),

                      // Saved Items List
                      Expanded(
                        child: displayList.isEmpty
                            ? Center(
                                child: Text(
                                  "No $_selectedFilter properties saved yet",
                                  style: const TextStyle(color: AppColors.textSecondary),
                                ),
                              )
                            : RefreshIndicator(
                                color: AppColors.primary,
                                onRefresh: SavedStore.instance.syncSavedFromBackend,
                                child: ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                                  itemCount: displayList.length,
                                  itemBuilder: (context, index) {
                                    final item = displayList[index];
                                    return _buildModernSavedCard(item, index);
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

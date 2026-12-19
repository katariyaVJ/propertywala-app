import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/app_badge.dart';
import 'package:propertywala_app/core/widgets/app_card.dart';
import 'package:propertywala_app/core/widgets/empty_state_view.dart';
import 'package:propertywala_app/features/post_property/post_property_screen.dart';
import 'package:propertywala_app/features/profile/property_leads_screen.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  int _selectedFilter = 0; // 0: All, 1: Active, 2: Under Review

  @override
  void initState() {
    super.initState();
    _fetchMyListings();
  }

  Future<void> _fetchMyListings() async {
    try {
      final phone = SessionService.userPhone;
      final endpoint = "${ApiConstants.myProperties}?phone=${Uri.encodeComponent(phone)}";
      final response = await ApiClient.instance.get(endpoint);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<PropertyListingItem> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            fetched.add(PropertyListingItem(
              id: item["id"]?.toString() ?? "",
              title: item["title"] ?? "Untitled Property",
              locality: "${item["locality"] ?? ""}, ${item["city"] ?? ""}",
              price: item["price_display"] ?? "₹ ${(item["price"] ?? 0)}",
              status: item["status"] ?? "Under Review",
              views: item["views_count"] ?? 0,
              leads: item["leads_count"] ?? 0,
              date: "Recently Listed",
              propertyType: item["property_sub_type"] ?? "Property",
              role: item["posted_by_role"] ?? "Owner",
              bankName: item["bank_name"],
              rejectionReason: item["admin_review_note"],
            ));
          }
        }

        if (fetched.isNotEmpty) {
          final existingIds = fetched.map((e) => e.id).toSet();
          final offlineOnly = PropertyStore.instance.listings.where((e) => !existingIds.contains(e.id)).toList();
          PropertyStore.instance.listingsNotifier.value = [...fetched, ...offlineOnly];
        }
      }
    } catch (_) {}
  }

  void _confirmDelete(BuildContext context, PropertyListingItem item) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Property?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        content: Text(
          "Are you sure you want to delete \"${item.title}\"? All its received buyer leads will also be permanently removed.",
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel", style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () {
              PropertyStore.instance.deleteProperty(item.id);
              if (int.tryParse(item.id) != null) {
                ApiClient.instance.delete("${ApiConstants.properties}/${item.id}");
              }
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Property listing deleted successfully."),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Delete"),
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
        title: const Text("My Posted Listings"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            tooltip: "Post New",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PostPropertyScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<PropertyListingItem>>(
          valueListenable: PropertyStore.instance.listingsNotifier,
          builder: (context, allListings, _) {
            final activeCount = allListings.where((e) => e.status == "Active").length;
            final underReviewCount = allListings.where((e) => e.status == "Under Review").length;
            final rejectedCount = allListings.where((e) => e.status == "Rejected").length;

            final filterLabels = [
              "All (${allListings.length})",
              "Active ($activeCount)",
              "Under Review ($underReviewCount)",
              "Rejected ($rejectedCount)",
            ];

            List<PropertyListingItem> filteredList;
            if (_selectedFilter == 1) {
              filteredList = allListings.where((e) => e.status == "Active").toList();
            } else if (_selectedFilter == 2) {
              filteredList = allListings.where((e) => e.status == "Under Review").toList();
            } else if (_selectedFilter == 3) {
              filteredList = allListings.where((e) => e.status == "Rejected").toList();
            } else {
              filteredList = allListings;
            }

            return Column(
              children: [
                // Filter Pills
                Container(
                  margin: EdgeInsets.all(size.width * 0.04),
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: filterLabels.length,
                    itemBuilder: (context, idx) {
                      final isSelected = _selectedFilter == idx;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filterLabels[idx]),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (val) => setState(() => _selectedFilter = idx),
                        ),
                      );
                    },
                  ),
                ),

                // Listings Cards
                Expanded(
                  child: filteredList.isEmpty
                      ? EmptyStateView(
                          icon: Icons.home_work_outlined,
                          title: "No properties in this category",
                          subtitle: "Post your property to reach thousands of genuine buyers.",
                          buttonText: "Post Property Now",
                          onButtonPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const PostPropertyScreen()),
                            );
                          },
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _fetchMyListings,
                          child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            final item = filteredList[index];
                            final isActive = item.status == "Active";
                            final isRejected = item.status == "Rejected";

                            return AppCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          AppBadge(
                                            text: item.status,
                                            type: isActive
                                                ? BadgeType.success
                                                : isRejected
                                                    ? BadgeType.error
                                                    : BadgeType.warning,
                                          ),
                                          if (item.bankName != null) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.amber.shade100,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                item.bankName!,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.amber.shade900,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        item.date,
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${item.locality} • ${item.price}",
                                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  if (isRejected && item.rejectionReason != null && item.rejectionReason!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.red.shade200),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Icon(Icons.info_outline, size: 16, color: Colors.red.shade700),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Admin Rejection Reason:",
                                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.red.shade900),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.rejectionReason!,
                                                  style: TextStyle(fontSize: 11, color: Colors.red.shade800, height: 1.3),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),

                                  // Seller Contact Details Bar
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.grey.shade200),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.person_outline, size: 16, color: AppColors.primary),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            SessionService.userName.isNotEmpty
                                                ? SessionService.userName
                                                : "Seller User",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.phone_outlined, size: 14, color: AppColors.textSecondary),
                                        const SizedBox(width: 4),
                                        Text(
                                          SessionService.userPhone.isNotEmpty
                                              ? "+91 ${SessionService.userPhone}"
                                              : "+91 98765 43210",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // Leads & Actions Row
                                  Row(
                                    children: [
                                      // Leads button
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => PropertyLeadsScreen(
                                                  propertyId: item.id,
                                                  propertyTitle: item.title,
                                                  propertyPrice: item.price,
                                                ),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.people_alt, size: 15),
                                          label: Text(
                                            "Leads (${item.leads})",
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.primary,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 9),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Edit button
                                      OutlinedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => const PostPropertyScreen()),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                        ),
                                        child: const Text("Edit", style: TextStyle(fontSize: 12)),
                                      ),
                                      const SizedBox(width: 6),
                                      // Delete button
                                      IconButton(
                                        icon: Icon(Icons.delete_outline, size: 20, color: Colors.red.shade400),
                                        tooltip: "Delete listing",
                                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                        padding: EdgeInsets.zero,
                                        onPressed: () => _confirmDelete(context, item),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

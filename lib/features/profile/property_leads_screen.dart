import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/empty_state_view.dart';

class PropertyLeadsScreen extends StatefulWidget {
  final String propertyId;
  final String propertyTitle;
  final String propertyPrice;

  const PropertyLeadsScreen({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyPrice,
  });

  @override
  State<PropertyLeadsScreen> createState() => _PropertyLeadsScreenState();
}

class _PropertyLeadsScreenState extends State<PropertyLeadsScreen> {
  @override
  void initState() {
    super.initState();
    _fetchLeads();
  }

  Future<void> _fetchLeads() async {
    try {
      final pid = widget.propertyId;
      String endpoint = "${ApiConstants.leads}/my-seller-leads";
      if (int.tryParse(pid) != null) {
        endpoint = "${ApiConstants.leads}/property/$pid";
      }

      final response = await ApiClient.instance.get(endpoint);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<BuyerLead> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            fetched.add(BuyerLead(
              id: item["id"]?.toString() ?? "",
              propertyId: item["property_id"]?.toString() ?? widget.propertyId,
              propertyTitle: widget.propertyTitle,
              buyerName: item["buyer_name"] ?? "Buyer",
              buyerPhone: item["buyer_phone"] ?? "",
              buyerEmail: item["buyer_email"],
              intent: item["intent"] ?? "Self Use",
              timeline: item["timeline"] ?? "Immediately",
              source: item["source"] ?? "Contact Seller",
              createdAt: DateTime.tryParse(item["created_at"]?.toString() ?? "") ?? DateTime.now(),
            ));
          }
        }

        if (fetched.isNotEmpty) {
          final existingIds = fetched.map((e) => e.id).toSet();
          final offlineOnly = PropertyStore.instance.leadsNotifier.value.where((e) => !existingIds.contains(e.id)).toList();
          PropertyStore.instance.leadsNotifier.value = [...fetched, ...offlineOnly];
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Buyer Inquiries"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<BuyerLead>>(
          valueListenable: PropertyStore.instance.leadsNotifier,
          builder: (context, _, child) {
            final leads = PropertyStore.instance.getLeadsForProperty(widget.propertyId);

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _fetchLeads,
              child: Column(
                children: [
                  // Property Header Info Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(bottom: BorderSide(color: AppColors.divider)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.apartment_rounded, color: AppColors.primary, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.propertyTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.propertyPrice,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${leads.length} Leads",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),

                // Leads List
                Expanded(
                  child: leads.isEmpty
                      ? const EmptyStateView(
                          icon: Icons.person_search_outlined,
                          title: "No Inquiries Yet",
                          subtitle: "When genuine buyers send inquiry on this property, their name and mobile number will appear here.",
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                          itemCount: leads.length,
                          itemBuilder: (context, index) {
                            final lead = leads[index];
                            return _buildLeadCard(context, lead);
                          },
                        ),
                ),
              ],
            ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeadCard(BuildContext context, BuyerLead lead) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Buyer Name & Date
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  lead.buyerName.isNotEmpty ? lead.buyerName[0].toUpperCase() : "B",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lead.buyerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lead.timeAgo,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 12),

          // Row 2: Buyer Mobile Number Only
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                const Icon(Icons.phone_outlined, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  "Mobile: ",
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                Text(
                  "+91 ${lead.buyerPhone}",
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

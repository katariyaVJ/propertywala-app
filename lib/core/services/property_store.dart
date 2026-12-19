import 'package:flutter/foundation.dart';

class BuyerLead {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String buyerName;
  final String buyerPhone;
  final String? buyerEmail;
  final String intent; // "Self Use", "Investment"
  final String timeline; // "Immediately", "Within 30 Days", "Exploring"
  final String source; // "Contact Seller", "In-App Inquiry", "I'm Interested"
  final DateTime createdAt;

  BuyerLead({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.buyerName,
    required this.buyerPhone,
    this.buyerEmail,
    required this.intent,
    required this.timeline,
    required this.source,
    required this.createdAt,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    if (diff.inDays < 7) return "${diff.inDays}d ago";
    return "${createdAt.day}/${createdAt.month}/${createdAt.year}";
  }
}

class PropertyListingItem {
  final String id;
  final String title;
  final String locality;
  final String price;
  final String status; // "Active", "Under Review", "Sold / Rented"
  final int views;
  final int leads;
  final String date;
  final String propertyType;
  final String role; // Owner, Agent, Builder, Banker
  final String? bankName;
  final List<String> amenities;
  final String? area;
  final String? bhk;
  final String? rejectionReason;

  PropertyListingItem({
    required this.id,
    required this.title,
    required this.locality,
    required this.price,
    this.status = "Under Review",
    this.views = 0,
    this.leads = 0,
    required this.date,
    required this.propertyType,
    required this.role,
    this.bankName,
    this.amenities = const [],
    this.area,
    this.bhk,
    this.rejectionReason,
  });

  PropertyListingItem copyWith({
    int? leads,
    int? views,
    String? status,
    String? rejectionReason,
  }) {
    return PropertyListingItem(
      id: id,
      title: title,
      locality: locality,
      price: price,
      status: status ?? this.status,
      views: views ?? this.views,
      leads: leads ?? this.leads,
      date: date,
      propertyType: propertyType,
      role: role,
      bankName: bankName,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}

class PropertyStore {
  PropertyStore._();
  static final PropertyStore instance = PropertyStore._();

  // Observable property listings
  final ValueNotifier<List<PropertyListingItem>> listingsNotifier =
      ValueNotifier<List<PropertyListingItem>>([
    PropertyListingItem(
      id: "prop_1",
      title: "3 BHK Luxury Apartment in Godrej Woods",
      locality: "Sector 43, Noida",
      price: "₹ 1.45 Cr",
      status: "Active",
      views: 248,
      leads: 3,
      date: "Posted 5 days ago",
      propertyType: "Apartment / Flat",
      role: "Owner",
    ),
    PropertyListingItem(
      id: "prop_2",
      title: "2 BHK Furnished Flat near Metro Station",
      locality: "Andheri West, Mumbai",
      price: "₹ 85 Lakhs",
      status: "Under Review",
      views: 42,
      leads: 1,
      date: "Submitted yesterday",
      propertyType: "Apartment / Flat",
      role: "Owner",
    ),
  ]);

  // Observable buyer leads for seller
  final ValueNotifier<List<BuyerLead>> leadsNotifier =
      ValueNotifier<List<BuyerLead>>([
    BuyerLead(
      id: "lead_101",
      propertyId: "prop_1",
      propertyTitle: "3 BHK Luxury Apartment in Godrej Woods",
      buyerName: "Rahul Sharma",
      buyerPhone: "98251 77410",
      buyerEmail: "rahul.sharma@example.com",
      intent: "Self Use",
      timeline: "Immediately",
      source: "Contact Seller",
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    BuyerLead(
      id: "lead_102",
      propertyId: "prop_1",
      propertyTitle: "3 BHK Luxury Apartment in Godrej Woods",
      buyerName: "Deepak Patel",
      buyerPhone: "98980 12345",
      buyerEmail: "deepak.patel@gmail.com",
      intent: "Investment",
      timeline: "Within 30 Days",
      source: "In-App Inquiry",
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    BuyerLead(
      id: "lead_103",
      propertyId: "prop_1",
      propertyTitle: "3 BHK Luxury Apartment in Godrej Woods",
      buyerName: "Ananya Mehta",
      buyerPhone: "97123 45678",
      buyerEmail: null,
      intent: "Self Use",
      timeline: "Within 30 Days",
      source: "I'm Interested",
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    BuyerLead(
      id: "lead_201",
      propertyId: "prop_2",
      propertyTitle: "2 BHK Furnished Flat near Metro Station",
      buyerName: "Pooja Varma",
      buyerPhone: "98765 22110",
      buyerEmail: "pooja.v@outlook.com",
      intent: "Self Use",
      timeline: "Immediately",
      source: "In-App Inquiry",
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ]);

  List<PropertyListingItem> get listings => listingsNotifier.value;
  List<BuyerLead> get allLeads => leadsNotifier.value;

  List<BuyerLead> getLeadsForProperty(String propertyId) {
    return leadsNotifier.value.where((lead) => lead.propertyId == propertyId).toList();
  }

  void addProperty({
    required String title,
    required String locality,
    required String price,
    required String propertyType,
    required String role,
    String? bankName,
    List<String> amenities = const [],
    String? area,
    String? bhk,
  }) {
    final newItem = PropertyListingItem(
      id: "prop_${DateTime.now().millisecondsSinceEpoch}",
      title: title,
      locality: locality,
      price: price,
      status: "Under Review",
      views: 1,
      leads: 0,
      date: "Just now",
      propertyType: propertyType,
      role: role,
      bankName: bankName,
      amenities: amenities,
      area: area,
      bhk: bhk,
    );

    listingsNotifier.value = [newItem, ...listingsNotifier.value];
  }

  /// Called when buyer confirms explicit consent to share contact with seller
  void registerBuyerLead({
    required String propertyTitle,
    required String buyerName,
    required String buyerPhone,
    String? buyerEmail,
    required String intent,
    required String timeline,
    required String source,
  }) {
    // Match with existing property or assign to first property / create identifier
    String targetPropId = "prop_1";
    final matching = listingsNotifier.value.where((p) =>
        p.title.toLowerCase().trim() == propertyTitle.toLowerCase().trim()).toList();
    if (matching.isNotEmpty) {
      targetPropId = matching.first.id;
    }

    final newLead = BuyerLead(
      id: "lead_${DateTime.now().millisecondsSinceEpoch}",
      propertyId: targetPropId,
      propertyTitle: propertyTitle,
      buyerName: buyerName,
      buyerPhone: buyerPhone,
      buyerEmail: buyerEmail,
      intent: intent,
      timeline: timeline,
      source: source,
      createdAt: DateTime.now(),
    );

    // 1. Add lead to leadsNotifier
    leadsNotifier.value = [newLead, ...leadsNotifier.value];

    // 2. Increment leads count on the matching property in listingsNotifier
    listingsNotifier.value = listingsNotifier.value.map((p) {
      if (p.id == targetPropId) {
        return p.copyWith(leads: p.leads + 1);
      }
      return p;
    }).toList();
  }

  void deleteProperty(String id) {
    listingsNotifier.value = listingsNotifier.value.where((p) => p.id != id).toList();
    leadsNotifier.value = leadsNotifier.value.where((l) => l.propertyId != id).toList();
  }
}

import 'package:flutter/foundation.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/session_service.dart';

class RegisteredServiceItem {
  final String id;
  final String serviceCategory;
  final String name;
  final String firmName;
  final String phone;
  final String city;
  final int experienceYears;
  final List<String> specializations;
  final String status; // "pending", "approved", "rejected"
  final DateTime registeredAt;
  final String? rejectionReason;

  RegisteredServiceItem({
    required this.id,
    required this.serviceCategory,
    required this.name,
    required this.firmName,
    required this.phone,
    required this.city,
    required this.experienceYears,
    required this.specializations,
    this.status = "pending",
    required this.registeredAt,
    this.rejectionReason,
  });

  RegisteredServiceItem copyWith({
    String? status,
    String? rejectionReason,
  }) {
    return RegisteredServiceItem(
      id: id,
      serviceCategory: serviceCategory,
      name: name,
      firmName: firmName,
      phone: phone,
      city: city,
      experienceYears: experienceYears,
      specializations: specializations,
      status: status ?? this.status,
      registeredAt: registeredAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toProMap() {
    return {
      "id": id,
      "name": name,
      "firmName": firmName,
      "experience": "$experienceYears+ Years Experience",
      "expertise": specializations.isNotEmpty
          ? specializations.join(", ")
          : "$serviceCategory Specialist",
      "phone": "+91 $phone",
      "email": "${name.toLowerCase().replaceAll(' ', '.')}@example.com",
      "city": city,
      "rating": "5.0 (Newly Approved Expert)",
      "unlockFee": "₹ 48",
      "isNewlyApproved": true,
    };
  }
}

class ServiceApprovalStore {
  ServiceApprovalStore._();
  static final ServiceApprovalStore instance = ServiceApprovalStore._();

  final ValueNotifier<List<RegisteredServiceItem>> _itemsNotifier =
      ValueNotifier<List<RegisteredServiceItem>>([
    // Pre-loaded sample items to demonstrate admin status
    RegisteredServiceItem(
      id: "srv_demo_1",
      serviceCategory: "Lawyer / Advocate",
      name: "Adv. Suresh V. Joshi",
      firmName: "Joshi & Associates High Court Legal",
      phone: "9825012345",
      city: "Surat",
      experienceYears: 12,
      specializations: ["Sale Deed Drafting", "Litigation", "Partition Deed"],
      status: "approved",
      registeredAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    RegisteredServiceItem(
      id: "srv_demo_2",
      serviceCategory: "Interior & Vastu",
      name: "Kavita R. Sharma",
      firmName: "Aura Vastu & Modern Living",
      phone: "9879054321",
      city: "Ahmedabad",
      experienceYears: 8,
      specializations: ["Vedic Vastu", "Modular Kitchen", "Turnkey Interior"],
      status: "approved",
      registeredAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ]);

  ValueNotifier<List<RegisteredServiceItem>> get notifier => _itemsNotifier;

  List<RegisteredServiceItem> get allItems => List.unmodifiable(_itemsNotifier.value);

  List<RegisteredServiceItem> getApprovedForCategory(String category) {
    final cat = category.toLowerCase();
    return _itemsNotifier.value.where((item) {
      if (item.status != "approved") return false;
      final itemCat = item.serviceCategory.toLowerCase();
      if (cat.contains("title") || cat.contains("verification")) {
        return itemCat.contains("title") || itemCat.contains("verification");
      }
      if (cat.contains("lawyer") || cat.contains("advocate")) {
        return itemCat.contains("lawyer") || itemCat.contains("advocate");
      }
      if (cat.contains("interior") || cat.contains("vastu")) {
        return itemCat.contains("interior") || itemCat.contains("vastu");
      }
      if (cat.contains("bank") || cat.contains("loan")) {
        return itemCat.contains("bank") || itemCat.contains("loan");
      }
      return itemCat == cat;
    }).toList();
  }

  void addRegistration({
    required String serviceCategory,
    required String name,
    required String firmName,
    required String phone,
    required String city,
    required int experienceYears,
    required List<String> specializations,
  }) {
    final newItem = RegisteredServiceItem(
      id: "srv_${DateTime.now().millisecondsSinceEpoch}",
      serviceCategory: serviceCategory,
      name: name,
      firmName: firmName,
      phone: phone,
      city: city,
      experienceYears: experienceYears,
      specializations: specializations,
      status: "pending",
      registeredAt: DateTime.now(),
    );

    _itemsNotifier.value = [newItem, ..._itemsNotifier.value];
  }

  void updateStatus(String id, String newStatus, {String? reason}) {
    _itemsNotifier.value = _itemsNotifier.value.map((item) {
      if (item.id == id) {
        return item.copyWith(
          status: newStatus,
          rejectionReason: reason,
        );
      }
      return item;
    }).toList();
  }

  Future<void> syncFromBackend() async {
    try {
      final phone = SessionService.userPhone;
      final endpoint = "${ApiConstants.services}/my-requests?phone=${Uri.encodeComponent(phone)}";
      final response = await ApiClient.instance.get(endpoint);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<RegisteredServiceItem> fetched = [];
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final st = (item["status"] ?? "pending").toString().toLowerCase();
            fetched.add(RegisteredServiceItem(
              id: item["id"]?.toString() ?? "",
              serviceCategory: item["category"] ?? "Legal Title Verification",
              name: item["name"] ?? "",
              firmName: item["firm_name"] ?? item["name"] ?? "",
              phone: item["phone"] ?? phone,
              city: item["city"] ?? "Surat",
              experienceYears: item["experience_years"] ?? 3,
              specializations: (item["specializations"] is List)
                  ? (item["specializations"] as List).map((e) => e.toString()).toList()
                  : [],
              status: st,
              registeredAt: DateTime.tryParse(item["created_at"]?.toString() ?? "") ?? DateTime.now(),
              rejectionReason: (st == "rejected")
                  ? (item["rejection_reason"] ?? item["description"] ?? "Application not approved by admin.")
                  : null,
            ));
          }
        }

        if (fetched.isNotEmpty) {
          final existingIds = fetched.map((e) => e.id).toSet();
          final offlineOnly = _itemsNotifier.value.where((e) => !existingIds.contains(e.id)).toList();
          _itemsNotifier.value = [...fetched, ...offlineOnly];
        }
      }
    } catch (_) {}
  }
}


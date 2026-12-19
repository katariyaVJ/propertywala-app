import 'package:flutter/foundation.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';

class SavedPropertyItem {
  final String id;
  final String type; // "Buy", "Rent"
  final String title;
  final String locality;
  final String price;
  final String pricePerSqft;
  final String bhk;
  final String area;
  final String postedBy;
  final int imageIndex;
  final String dateSaved;

  SavedPropertyItem({
    required this.id,
    required this.type,
    required this.title,
    required this.locality,
    required this.price,
    required this.pricePerSqft,
    required this.bhk,
    required this.area,
    required this.postedBy,
    required this.imageIndex,
    required this.dateSaved,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "type": type,
      "title": title,
      "locality": locality,
      "price": price,
      "pricePerSqft": pricePerSqft,
      "bhk": bhk,
      "area": area,
      "postedBy": postedBy,
      "imageIndex": imageIndex,
      "dateSaved": dateSaved,
    };
  }
}

class SavedStore {
  SavedStore._();
  static final SavedStore instance = SavedStore._();

  final ValueNotifier<List<SavedPropertyItem>> savedNotifier =
      ValueNotifier<List<SavedPropertyItem>>([
    SavedPropertyItem(
      id: "prop_1",
      type: "Buy",
      title: "3 BHK Luxury Apartment in Godrej Woods",
      locality: "Sector 43, Noida",
      price: "₹ 1.45 Cr",
      pricePerSqft: "₹ 8,500/sq.ft",
      bhk: "3 BHK",
      area: "1,700 sq.ft",
      postedBy: "Owner",
      imageIndex: 0,
      dateSaved: "Saved 2 days ago",
    ),
    SavedPropertyItem(
      id: "prop_2",
      type: "Buy",
      title: "4 BHK Independent Gated Villa",
      locality: "Whitefield, Bangalore",
      price: "₹ 2.80 Cr",
      pricePerSqft: "₹ 9,300/sq.ft",
      bhk: "4 BHK",
      area: "3,000 sq.ft",
      postedBy: "Builder",
      imageIndex: 1,
      dateSaved: "Saved 4 days ago",
    ),
    SavedPropertyItem(
      id: "prop_3",
      type: "Rent",
      title: "2 BHK Prime Garden View Apartment",
      locality: "Vesu, Surat",
      price: "₹ 28,000/mo",
      pricePerSqft: "Deposit: ₹ 75,000",
      bhk: "2 BHK",
      area: "1,310 sq.ft",
      postedBy: "Owner",
      imageIndex: 2,
      dateSaved: "Saved 1 week ago",
    ),
  ]);

  List<SavedPropertyItem> get items => savedNotifier.value;

  bool isSaved(String title) {
    return savedNotifier.value.any(
      (item) => item.title.trim().toLowerCase() == title.trim().toLowerCase(),
    );
  }

  void toggleSave({
    required String title,
    required String locality,
    required String price,
    required String pricePerSqft,
    required String bhk,
    required String area,
    required String postedBy,
    int imageIndex = 0,
    String type = "Buy",
    String? propertyId,
  }) {
    final existingIndex = savedNotifier.value.indexWhere(
      (item) => item.title.trim().toLowerCase() == title.trim().toLowerCase(),
    );

    if (existingIndex >= 0) {
      final updated = List<SavedPropertyItem>.from(savedNotifier.value);
      updated.removeAt(existingIndex);
      savedNotifier.value = updated;
    } else {
      final newItem = SavedPropertyItem(
        id: propertyId ?? "saved_${DateTime.now().millisecondsSinceEpoch}",
        type: type,
        title: title,
        locality: locality,
        price: price,
        pricePerSqft: pricePerSqft,
        bhk: bhk,
        area: area,
        postedBy: postedBy,
        imageIndex: imageIndex,
        dateSaved: "Just now",
      );
      savedNotifier.value = [newItem, ...savedNotifier.value];
    }

    // Background sync to backend if online & property ID is numeric
    if (propertyId != null && int.tryParse(propertyId) != null) {
      ApiClient.instance.post("${ApiConstants.saved}/toggle/$propertyId");
    }
  }

  void removeById(String id) {
    savedNotifier.value = savedNotifier.value.where((p) => p.id != id).toList();
    if (int.tryParse(id) != null) {
      ApiClient.instance.post("${ApiConstants.saved}/toggle/$id");
    }
  }

  /// Sync saved properties from live Backend API
  Future<void> syncSavedFromBackend() async {
    try {
      final response = await ApiClient.instance.get(ApiConstants.saved);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        final List<SavedPropertyItem> fetched = [];
        for (int i = 0; i < list.length; i++) {
          final item = list[i];
          if (item is Map<String, dynamic>) {
            fetched.add(SavedPropertyItem(
              id: item["id"]?.toString() ?? "prop_$i",
              type: item["intent"] == "Rent" ? "Rent" : "Buy",
              title: item["title"]?.toString() ?? "Saved Property",
              locality: "${item["locality"] ?? ""}, ${item["city"] ?? ""}",
              price: item["price_display"]?.toString() ?? "₹ ${(item["price"] ?? 0)}",
              pricePerSqft: item["price_per_sqft"]?.toString() ?? "",
              bhk: item["bhk"]?.toString() ?? "Apartment",
              area: "${item["area_value"] ?? ""} ${item["area_unit"] ?? "Sq.Ft"}",
              postedBy: item["posted_by_role"]?.toString() ?? "Owner",
              imageIndex: i % 5,
              dateSaved: "Recently Saved",
            ));
          }
        }

        if (fetched.isNotEmpty) {
          savedNotifier.value = fetched;
        }
      }
    } catch (_) {}
  }
}


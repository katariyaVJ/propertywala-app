import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class PostPropertyScreen extends StatefulWidget {
  const PostPropertyScreen({super.key});

  @override
  State<PostPropertyScreen> createState() => _PostPropertyScreenState();
}

class _PostPropertyScreenState extends State<PostPropertyScreen> {
  int _currentStep = 0; // 3 Simple Steps: 0 = Property Basics, 1 = Price & Area, 2 = Photos & Contact

  // Step 1: Basics
  String _userRole = "Owner"; // Owner, Agent, Builder, Banker
  String _intent = "Sell"; // Sell, Rent, Bank Auction
  String _bankerAssetType = "Property"; // Property or Vehicle (Only for Banker)

  // Vehicle specific fields (for Banker)
  String _vehicleCategory = "Car / SUV"; // Car / SUV, Bike / Two Wheeler, Scooter, Commercial Truck, Other
  final TextEditingController _vehicleModelController = TextEditingController(text: "Toyota Fortuner 4x4");
  final TextEditingController _vehicleKmController = TextEditingController(text: "35000");
  String _vehicleOwnerType = "1st Owner"; // 1st Owner, 2nd Owner, 3rd Owner
  String _vehicleFuelType = "Diesel"; // Diesel, Petrol, Electric, CNG
  String _vehicleTransmission = "Automatic"; // Manual, Automatic
  final TextEditingController _vehicleMakeYearController = TextEditingController(text: "2022");
  final TextEditingController _vehicleRegNumberController = TextEditingController();

  String _subType = "Apartment / Flat";
  String _selectedBhk = "2 BHK";
  String _selectedBathrooms = "2 Baths";
  String _selectedBalconies = "1 Balcony";
  String _selectedCommercialType = "Office Space";
  String _selectedFarmType = "Agricultural Land";
  String _selectedPlotType = "Residential NA Plot";
  String _selectedBankName = "SBI";
  final List<String> _bankList = ["SBI", "HDFC Bank", "ICICI Bank", "PNB", "BOB", "Axis Bank", "Kotak Bank"];
  final TextEditingController _auctionDateController = TextEditingController(text: "15 Nov 2026");
  final TextEditingController _emdController = TextEditingController();
  final TextEditingController _borrowerNameController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();
  final TextEditingController _cityController = TextEditingController(text: "Surat");
  final TextEditingController _societyController = TextEditingController();
  final TextEditingController _localityController = TextEditingController();

  // Dynamic Structure Fields for Senior Property Dealer / Developer flow
  final TextEditingController _plotLengthController = TextEditingController(); // e.g. 12 or 20 ft
  final TextEditingController _plotWidthController = TextEditingController(); // e.g. 38 or 40 ft
  String _selectedTotalFloors = "G + 1 (2 Floors)"; // Ground Floor Only, G + 1 (2 Floors), G + 2 (3 Floors), G + 3 (4 Floors), G + 4 (5 Floors), Basement + G + 3
  String _selectedFacing = "East"; // East, North, North-East (Ishan), West, South
  String _selectedRoadWidth = "30 Ft Main Road"; // 20 Ft Internal Road, 24 Ft Road, 30 Ft Main Road, 40 Ft Wide Road, 60 Ft+ Commercial Road
  String _selectedPropertyAge = "New Construction"; // New, 1-3 Yrs, 3-5 Yrs, 5-10 Yrs, 10+ Yrs

  // Step 2: Price & Area & Amenities
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _superAreaController = TextEditingController();
  String _selectedAreaType = "Carpet Area"; // Carpet Area, Built-up Area, Super Built-up Area, Total Plot Area
  String _selectedAreaUnit = "Sq.Ft"; // Sq.Ft, Var (Sq.Yard), Vigha, Acre, Guntha, Hectare, Sq.Meter, Foot
  bool _includeSuperArea = false;
  String _furnishing = "Semi-Furnished";
  bool _isNegotiable = true;
  final Set<String> _selectedAmenities = {};

  List<Map<String, dynamic>> get _currentAmenities {
    if (_subType.contains("Farm")) {
      return const [
        {"name": "Borewell / Tube Well", "icon": Icons.water_drop_outlined},
        {"name": "Electricity Connection", "icon": Icons.bolt_outlined},
        {"name": "Fencing / Boundary", "icon": Icons.fence_outlined},
        {"name": "Drip / Canal Irrigation", "icon": Icons.water_outlined},
        {"name": "Farm Pond (તળાવ)", "icon": Icons.waves_outlined},
        {"name": "Tractor Road Access", "icon": Icons.agriculture_outlined},
        {"name": "Storage Godown / Shed", "icon": Icons.warehouse_outlined},
        {"name": "Farm House Structure", "icon": Icons.cottage_outlined},
        {"name": "Fruit Trees / Orchard", "icon": Icons.park_outlined},
        {"name": "Solar Pump", "icon": Icons.solar_power_outlined},
        {"name": "Fertile Black Soil", "icon": Icons.terrain_outlined},
        {"name": "CCTV Surveillance", "icon": Icons.videocam_outlined},
      ];
    } else if (_subType.contains("Plot") || _subType.contains("Land")) {
      return const [
        {"name": "Boundary Wall", "icon": Icons.border_all_outlined},
        {"name": "Gated Society Entry", "icon": Icons.door_sliding_outlined},
        {"name": "30 Ft Internal Road", "icon": Icons.add_road_outlined},
        {"name": "Water Pipeline Connection", "icon": Icons.water_drop_outlined},
        {"name": "Underground Drainage Line", "icon": Icons.water_damage_outlined},
        {"name": "Street Lights", "icon": Icons.lightbulb_outlined},
        {"name": "Security Cabin", "icon": Icons.shield_outlined},
        {"name": "Common Garden Plot", "icon": Icons.park_outlined},
        {"name": "Clear Title / NA / NOC", "icon": Icons.verified_user_outlined},
        {"name": "Electricity Polls", "icon": Icons.bolt_outlined},
      ];
    } else if (_subType.contains("Commercial")) {
      return const [
        {"name": "High-Speed Elevators", "icon": Icons.elevator_outlined},
        {"name": "24/7 Power Backup", "icon": Icons.bolt_outlined},
        {"name": "Reserved Basement Parking", "icon": Icons.local_parking_rounded},
        {"name": "Visitor Parking", "icon": Icons.directions_car_outlined},
        {"name": "Central AC / Ducting", "icon": Icons.ac_unit_outlined},
        {"name": "Fire Safety System", "icon": Icons.fire_extinguisher_outlined},
        {"name": "24/7 Security & CCTV", "icon": Icons.shield_outlined},
        {"name": "Loading / Unloading Dock", "icon": Icons.local_shipping_outlined},
        {"name": "Cafeteria / Food Court", "icon": Icons.restaurant_outlined},
        {"name": "Conference / Meeting Room", "icon": Icons.meeting_room_outlined},
        {"name": "EV Charging Station", "icon": Icons.ev_station_outlined},
      ];
    } else {
      // Flat / Apartment / Villa
      return const [
        {"name": "Lift / Elevator", "icon": Icons.elevator_outlined},
        {"name": "Reserved Parking", "icon": Icons.local_parking_rounded},
        {"name": "Garden / Park", "icon": Icons.park_outlined},
        {"name": "Temple / Mandir", "icon": Icons.temple_hindu_outlined},
        {"name": "Gym / Fitness Center", "icon": Icons.fitness_center_rounded},
        {"name": "24/7 Security", "icon": Icons.shield_outlined},
        {"name": "Power Backup", "icon": Icons.bolt_outlined},
        {"name": "Gas Pipeline", "icon": Icons.propane_tank_outlined},
        {"name": "Swimming Pool", "icon": Icons.pool_rounded},
        {"name": "Children Play Area", "icon": Icons.child_care_rounded},
        {"name": "CCTV Surveillance", "icon": Icons.videocam_outlined},
        {"name": "Clubhouse", "icon": Icons.sports_tennis_outlined},
        {"name": "Water Storage", "icon": Icons.water_drop_outlined},
        {"name": "Fire Safety System", "icon": Icons.fire_extinguisher_outlined},
        {"name": "EV Charging Station", "icon": Icons.ev_station_outlined},
      ];
    }
  }

  final List<String> _customAmenities = [];

  // Step 3: Photos & Phone (Seller Image Upload - Max 4 Images)
  static const int _maxPhotos = 4;
  final TextEditingController _phoneController = TextEditingController(text: "9876543210");
  final List<Map<String, String>> _uploadedPhotos = [
    {"name": "Living Room (Cover Photo)", "image": "assets/images/home1.jpg"},
    {"name": "Master Bedroom", "image": "assets/images/home2.jpg"},
  ];
  bool _agreedToTerms = true;

  final List<String> _subTypes = [
    "Apartment / Flat",
    "Independent House / Villa",
    "Tenament / Row House",
    "Plot / NA Land",
    "Commercial Shop / Office",
    "Farm Land / Agricultural",
  ];

  List<String> get _availableAreaUnits {
    if (_subType.contains("Farm") || _subType.contains("Plot") || _subType.contains("Land")) {
      return ["Vigha", "Acre", "Guntha", "Hectare", "Var (Sq.Yard)", "Sq.Ft", "Sq.Meter", "Foot"];
    }
    return ["Sq.Ft", "Var (Sq.Yard)", "Sq.Meter", "Foot", "Vigha", "Acre", "Guntha", "Hectare"];
  }

  List<String> get _availableAreaTypes {
    if (_subType.contains("Farm")) {
      return ["Farm Land Area", "Total Plot Area", "Carpet Area", "Super Built-up Area"];
    } else if (_subType.contains("Plot") || _subType.contains("Land")) {
      return ["Total Plot Area", "Built-up Area", "Carpet Area", "Super Built-up Area"];
    }
    return ["Carpet Area", "Built-up Area", "Super Built-up Area", "Total Plot Area"];
  }

  void _onSubTypeSelected(String type) {
    setState(() {
      _subType = type;
      if (type.contains("Farm")) {
        _selectedAreaType = "Farm Land Area";
        _selectedAreaUnit = "Vigha";
      } else if (type.contains("Plot") || type.contains("Land")) {
        _selectedAreaType = "Total Plot Area";
        _selectedAreaUnit = "Var (Sq.Yard)";
      } else {
        _selectedAreaType = "Carpet Area";
        _selectedAreaUnit = "Sq.Ft";
      }
    });
  }

  void _nextStep() async {
    if (_currentStep == 0) {
      if (_societyController.text.trim().isEmpty) {
        ToastService.error("Please enter Project or Society Name", context: context);
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_areaController.text.trim().isEmpty) {
        ToastService.error("Please enter $_selectedAreaType in $_selectedAreaUnit", context: context);
        return;
      }
      if (_priceController.text.trim().isEmpty) {
        ToastService.error("Please enter price or monthly rent", context: context);
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (_uploadedPhotos.isEmpty) {
        ToastService.error("Please add at least 1 photo of your property (Max $_maxPhotos)", context: context);
        return;
      }
      if (_uploadedPhotos.length > _maxPhotos) {
        ToastService.error("Maximum $_maxPhotos photos allowed", context: context);
        return;
      }
      if (_phoneController.text.trim().length < 10) {
        ToastService.error("Please enter valid 10-digit contact number", context: context);
        return;
      }
      if (!_agreedToTerms) {
        ToastService.error("Please confirm accuracy declaration", context: context);
        return;
      }

      final isOnline = await ToastService.ensureConnected();
      if (!isOnline) return;
      if (!mounted) return;

      // Sync property/vehicle listing into PropertyStore so it shows in My Properties immediately
      final isBankerVehicle = _userRole == "Banker" && _bankerAssetType == "Vehicle";
      final societyName = _societyController.text.trim();
      final localityName = _localityController.text.trim();
      final fullLocality = localityName.isNotEmpty
          ? "$societyName, $localityName, ${_cityController.text.trim()}"
          : "$societyName, ${_cityController.text.trim()}";

      final isHouseOrVilla = _subType.contains("House") || _subType.contains("Villa") || _subType.contains("Tenament");
      final plotDim = (_plotLengthController.text.trim().isNotEmpty && _plotWidthController.text.trim().isNotEmpty)
          ? " (${_plotLengthController.text.trim()}×${_plotWidthController.text.trim()} Ft - $_selectedTotalFloors)"
          : "";

      final displayTitle = isBankerVehicle
          ? "$_selectedBankName Auction: ${_vehicleModelController.text.trim()} (${_vehicleMakeYearController.text.trim()})"
          : _userRole == "Banker"
              ? "$_selectedBankName Bank Auction - $_subType"
              : isHouseOrVilla
                  ? "$_selectedBhk Row House$plotDim in $societyName"
                  : "$_selectedBhk in $societyName";

      PropertyStore.instance.addProperty(
        title: displayTitle,
        locality: fullLocality,
        price: _formatPriceHelper(_priceController.text.trim()),
        propertyType: isBankerVehicle ? "Bank Auction Vehicle" : _subType,
        role: _userRole,
        bankName: _userRole == "Banker" ? _selectedBankName : null,
        amenities: _selectedAmenities.toList(),
        area: "${_areaController.text.trim()} $_selectedAreaUnit",
        bhk: _selectedBhk,
      );

      // Asynchronously dispatch to Laravel backend API
      try {
        final photosPayload = _uploadedPhotos.map((p) => {
          'image_url': 'https://images.unsplash.com/photo-1560518883-ce09059eeffa?auto=format&fit=crop&w=800&q=80',
          'url': 'https://images.unsplash.com/photo-1560518883-ce09059eeffa?auto=format&fit=crop&w=800&q=80',
          'label': p['name'] ?? 'Photo',
          'is_cover': _uploadedPhotos.indexOf(p) == 0,
        }).toList();

        await ApiClient.instance.post(
          ApiConstants.properties,
          body: {
            'title': displayTitle,
            'intent': _intent,
            'asset_type': isBankerVehicle ? 'Vehicle' : 'Property',
            'property_sub_type': isBankerVehicle ? _vehicleCategory : _subType,
            'price': double.tryParse(_priceController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 1000000,
            'price_display': _formatPriceHelper(_priceController.text.trim()),
            'society_or_yard': societyName,
            'locality': localityName.isNotEmpty ? localityName : societyName,
            'city': _cityController.text.trim().isNotEmpty ? _cityController.text.trim() : 'Surat',
            'bhk': _selectedBhk,
            'bathrooms': _selectedBathrooms,
            'balconies': _selectedBalconies,
            'structure_floors': _selectedTotalFloors,
            'plot_dimensions': (_plotLengthController.text.trim().isNotEmpty && _plotWidthController.text.trim().isNotEmpty)
                ? "${_plotLengthController.text.trim()} x ${_plotWidthController.text.trim()} Ft"
                : null,
            'facing': _selectedFacing,
            'road_width': _selectedRoadWidth,
            'area_value': double.tryParse(_areaController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 1000,
            'area_unit': _selectedAreaUnit,
            'furnishing': _furnishing,
            'amenities': _selectedAmenities.toList(),
            'contact_phone': _phoneController.text.trim(),
            'phone': _phoneController.text.trim(),
            'posted_by_name': SessionService.userName,
            'posted_by_role': _userRole,
            'is_bank_auction': _intent == 'Bank Auction' || _userRole == 'Banker',
            'bank_name': (_intent == 'Bank Auction' || _userRole == 'Banker') ? _selectedBankName : null,
            'auction_date': (_intent == 'Bank Auction' || _userRole == 'Banker') ? _auctionDateController.text.trim() : null,
            'emd_amount': (_intent == 'Bank Auction' || _userRole == 'Banker')
                ? double.tryParse(_emdController.text.replaceAll(RegExp(r'[^0-9.]'), ''))
                : null,
            'borrower_name': (_intent == 'Bank Auction' || _userRole == 'Banker') ? _borrowerNameController.text.trim() : null,
            'bank_branch_or_yard': (_intent == 'Bank Auction' || _userRole == 'Banker') ? _branchController.text.trim() : null,
            'vehicle_category': isBankerVehicle ? _vehicleCategory : null,
            'vehicle_model': isBankerVehicle ? _vehicleModelController.text.trim() : null,
            'vehicle_make_year': isBankerVehicle ? int.tryParse(_vehicleMakeYearController.text.trim()) : null,
            'vehicle_km_driven': isBankerVehicle ? int.tryParse(_vehicleKmController.text.replaceAll(RegExp(r'[^0-9]'), '')) : null,
            'vehicle_owner_type': isBankerVehicle ? _vehicleOwnerType : null,
            'vehicle_fuel_type': isBankerVehicle ? _vehicleFuelType : null,
            'vehicle_transmission': isBankerVehicle ? _vehicleTransmission : null,
            'vehicle_reg_number': isBankerVehicle ? _vehicleRegNumberController.text.trim() : null,
            'photos': photosPayload,
            'images': photosPayload,
          },
        );
      } catch (e) {
        debugPrint("Error sending property to backend: $e");
      }

      if (!mounted) return;

      ToastService.success(
        isBankerVehicle ? "Vehicle auction listing submitted successfully!" : "Property listing submitted successfully!",
        context: context,
      );
      _showSuccessDialog();
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void _showAddCustomAmenityDialog() {
    final customController = TextEditingController();
    final suggestions = [
      "Solar Rooftop",
      "Jogging Track",
      "EV Charging Point",
      "Intercom Facility",
      "Badminton Court",
      "Library / Study Room",
      "Terrace Garden",
      "Senior Citizen Gazebo",
      "Indoor Games Room",
      "Squash Court",
      "Pet Park",
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;

          return Container(
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 16),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.add_circle, color: AppColors.primary, size: 22),
                        SizedBox(width: 8),
                        Text(
                          "Add Other Amenity",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.pop(ctx),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  "Type custom amenity name or tap a quick suggestion below:",
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: customController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: "Amenity Name",
                    hintText: "e.g. Solar Power, Gazebo, Security Cabin",
                    prefixIcon: const Icon(Icons.stars_rounded, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.check_circle, color: AppColors.primary),
                      onPressed: () {
                        final val = customController.text.trim();
                        if (val.isEmpty) {
                          ToastService.warning("Please enter amenity name", context: context);
                          return;
                        }
                        _addCustomAmenity(val);
                        Navigator.pop(ctx);
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onSubmitted: (val) {
                    final trimmed = val.trim();
                    if (trimmed.isNotEmpty) {
                      _addCustomAmenity(trimmed);
                      Navigator.pop(ctx);
                    }
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  "Quick Suggestions:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: suggestions.map((sug) {
                    final isAlreadyAdded = _selectedAmenities.contains(sug) || _customAmenities.contains(sug);
                    return ActionChip(
                      avatar: Icon(
                        isAlreadyAdded ? Icons.check : Icons.add,
                        size: 14,
                        color: isAlreadyAdded ? Colors.green : AppColors.primary,
                      ),
                      label: Text(sug),
                      labelStyle: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isAlreadyAdded ? Colors.green.shade800 : AppColors.textPrimary,
                      ),
                      backgroundColor: isAlreadyAdded ? Colors.green.shade50 : AppColors.background,
                      side: BorderSide(color: isAlreadyAdded ? Colors.green : AppColors.divider),
                      onPressed: () {
                        if (!isAlreadyAdded) {
                          _addCustomAmenity(sug);
                          setModalState(() {});
                          Navigator.pop(ctx);
                        } else {
                          ToastService.info("'$sug' is already added", context: context);
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      final val = customController.text.trim();
                      if (val.isEmpty) {
                        ToastService.warning("Please enter amenity name", context: context);
                        return;
                      }
                      _addCustomAmenity(val);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("Add Amenity", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      ),
    );
  }

  void _addCustomAmenity(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (!_customAmenities.contains(trimmed) &&
        !_currentAmenities.any((a) => (a["name"] as String).toLowerCase() == trimmed.toLowerCase())) {
      setState(() {
        _customAmenities.add(trimmed);
        _selectedAmenities.add(trimmed);
      });
      ToastService.success("Added '$trimmed' to amenities!", context: context);
    } else {
      setState(() {
        _selectedAmenities.add(trimmed);
      });
      ToastService.info("'$trimmed' selected", context: context);
    }
  }

  void _removeCustomAmenity(String name) {
    setState(() {
      _customAmenities.remove(name);
      _selectedAmenities.remove(name);
    });
    ToastService.info("Removed '$name'", context: context);
  }

  void _addSellerPhoto() {
    if (_uploadedPhotos.length >= _maxPhotos) {
      ToastService.info("Maximum $_maxPhotos photos allowed.", context: context);
      return;
    }

    final availableOptions = [
      {"name": "Living Room (Main View)", "image": "assets/images/home1.jpg"},
      {"name": "Master Bedroom", "image": "assets/images/home2.jpg"},
      {"name": "Modular Kitchen", "image": "assets/images/home3.jpg"},
      {"name": "Balcony / View", "image": "assets/images/home4.jpg"},
      {"name": "Building Exterior", "image": "assets/images/home5.jpg"},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Upload Property Photo",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${_uploadedPhotos.length}/$_maxPhotos Selected",
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                "Upload from device gallery, camera, or choose a room preset:",
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 14),

              // Quick Source Action Buttons (Camera & Gallery upload)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (_uploadedPhotos.length >= _maxPhotos) {
                          ToastService.info("Maximum $_maxPhotos photos allowed.", context: context);
                          Navigator.pop(ctx);
                          return;
                        }
                        Navigator.pop(ctx);
                        final photoIndex = (_uploadedPhotos.length % 5) + 1;
                        final defaultLabel = _uploadedPhotos.isEmpty
                            ? "Living Room (Cover Photo)"
                            : "Gallery Photo ${_uploadedPhotos.length + 1}";
                        setState(() {
                          _uploadedPhotos.add({
                            "name": defaultLabel,
                            "image": "assets/images/home$photoIndex.jpg",
                          });
                        });
                        ToastService.success("Photo selected from Gallery (${_uploadedPhotos.length}/$_maxPhotos)!", context: context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.photo_library_rounded, color: AppColors.primary, size: 26),
                            SizedBox(height: 6),
                            Text("Choose from Gallery", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (_uploadedPhotos.length >= _maxPhotos) {
                          ToastService.info("Maximum $_maxPhotos photos allowed.", context: context);
                          Navigator.pop(ctx);
                          return;
                        }
                        Navigator.pop(ctx);
                        final photoIndex = (_uploadedPhotos.length % 5) + 1;
                        final defaultLabel = _uploadedPhotos.isEmpty
                            ? "Cover Photo (Camera)"
                            : "Camera Capture ${_uploadedPhotos.length + 1}";
                        setState(() {
                          _uploadedPhotos.add({
                            "name": defaultLabel,
                            "image": "assets/images/home$photoIndex.jpg",
                          });
                        });
                        ToastService.success("Photo captured from Camera (${_uploadedPhotos.length}/$_maxPhotos)!", context: context);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.camera_alt_rounded, color: Colors.green, size: 26),
                            SizedBox(height: 6),
                            Text("Take from Camera", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text(
                "Or tap room preset to add directly:",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),

              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableOptions.length,
                  itemBuilder: (context, index) {
                    final opt = availableOptions[index];
                    final isAlreadyAdded = _uploadedPhotos.any((p) => p["name"] == opt["name"]);

                    return GestureDetector(
                      onTap: isAlreadyAdded
                          ? null
                          : () {
                              if (_uploadedPhotos.length >= _maxPhotos) {
                                ToastService.info("Maximum $_maxPhotos photos allowed.", context: context);
                                Navigator.pop(ctx);
                                return;
                              }
                              Navigator.pop(ctx);
                              setState(() {
                                _uploadedPhotos.add(opt);
                              });
                              ToastService.success("Added photo: ${opt['name']} (${_uploadedPhotos.length}/$_maxPhotos)", context: context);
                            },
                      child: Container(
                        width: 105,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isAlreadyAdded ? Colors.green : AppColors.divider,
                            width: isAlreadyAdded ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(9),
                              child: Image.asset(
                                opt["image"]!,
                                width: 105,
                                height: 110,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Container(
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(9)),
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black87],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 6,
                              left: 4,
                              right: 4,
                              child: Text(
                                opt["name"]!,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (isAlreadyAdded)
                              const Positioned(
                                top: 4,
                                right: 4,
                                child: CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Colors.green,
                                  child: Icon(Icons.check, size: 12, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _renamePhoto(int index) {
    final currentName = _uploadedPhotos[index]["name"] ?? "";
    final editController = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Edit Photo Label", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: TextField(
          controller: editController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: "Photo Label",
            hintText: "e.g. Living Hall, Balcony View, Modular Kitchen",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              final newName = editController.text.trim();
              if (newName.isNotEmpty) {
                setState(() {
                  _uploadedPhotos[index]["name"] = newName;
                });
                ToastService.info("Photo renamed to '$newName'", context: context);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _removePhoto(int index) {
    final removed = _uploadedPhotos[index]["name"] ?? "Photo";
    setState(() {
      _uploadedPhotos.removeAt(index);
    });
    ToastService.info("Removed '$removed' (${_uploadedPhotos.length}/$_maxPhotos left)", context: context);
  }

  void _showSuccessDialog() {
    final isAuction = _intent == "Bank Auction" || _userRole == "Banker";
    final isBankerVehicle = _userRole == "Banker" && _bankerAssetType == "Vehicle";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isBankerVehicle
                  ? "Vehicle Auction Listed!"
                  : isAuction
                      ? "Bank Auction Listed!"
                      : "Property Submitted!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              isBankerVehicle
                  ? "Your $_selectedBankName Bank seized vehicle '${_vehicleModelController.text.trim()}' at ${_societyController.text.isEmpty ? 'Central Yard, Surat' : _societyController.text} has been listed in Bank Auction Vehicles."
                  : isAuction
                      ? "Your $_selectedBankName Bank Auction property in ${_societyController.text.isEmpty ? 'Surat' : _societyController.text} has been listed and moved to the Bank Auction section."
                      : "Your $_selectedBhk in ${_societyController.text.isEmpty ? 'Surat' : _societyController.text} has been listed. You can manage it from 'My Properties' anytime.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // close post screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Go to Home"),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPriceHelper(String rawText) {
    if (rawText.isEmpty) return "";
    final numVal = double.tryParse(rawText.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (numVal == null) return "";

    if (_intent == "Rent") {
      return "₹ ${numVal.toStringAsFixed(0)} / mo";
    }

    if (numVal >= 10000000) {
      return "₹ ${(numVal / 10000000).toStringAsFixed(2)} Cr";
    } else if (numVal >= 100000) {
      return "₹ ${(numVal / 100000).toStringAsFixed(2)} Lakhs";
    }
    return "₹ ${numVal.toStringAsFixed(0)}";
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Post Property"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _prevStep,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Simple 3 Step Progress Bar
            _buildStepperHeader(),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _buildCurrentStepContent(),
              ),
            ),

            // Bottom Buttons
            _buildBottomButtons(size),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperHeader() {
    final titles = ["Basic Details", "Price & Area", "Photos & Contact"];
    final stepIcons = [Icons.domain_outlined, Icons.price_change_outlined, Icons.add_a_photo_outlined];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(3, (index) {
              final isDone = _currentStep > index;
              final isCurrent = _currentStep == index;
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? AppColors.primary.withValues(alpha: 0.08)
                              : isDone
                                  ? const Color(0xFFDCFCE7)
                                  : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCurrent
                                ? AppColors.primary
                                : isDone
                                    ? Colors.green.shade400
                                    : AppColors.divider,
                            width: isCurrent ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isDone ? Icons.check_circle_rounded : stepIcons[index],
                              size: 16,
                              color: isDone
                                  ? Colors.green.shade700
                                  : isCurrent
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                titles[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isCurrent || isDone ? FontWeight.bold : FontWeight.w500,
                                  color: isDone
                                      ? Colors.green.shade800
                                      : isCurrent
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index < 2)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade400),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            borderRadius: BorderRadius.circular(4),
            minHeight: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return const SizedBox.shrink();
    }
  }

  // ================= STEP 1: Basic Details =================
  Widget _buildStep1() {
    final isBankerVehicle = (_intent == "Bank Auction" || _userRole == "Banker") && _bankerAssetType == "Vehicle";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("I want to"),
        const SizedBox(height: 10),
        Row(
          children: [
            {"label": "Sell", "icon": Icons.sell_outlined, "subtitle": "Direct Sale"},
            {"label": "Rent", "icon": Icons.key_outlined, "subtitle": "To Let"},
            {"label": "Bank Auction", "icon": Icons.gavel_outlined, "subtitle": "SARFAESI"},
          ].map((typeItem) {
            final type = typeItem["label"] as String;
            final icon = typeItem["icon"] as IconData;
            final subtitle = typeItem["subtitle"] as String;
            final isSelected = _intent == type;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _intent = type;
                    if (type == "Bank Auction") {
                      _userRole = "Banker";
                    } else if (_userRole == "Banker") {
                      _userRole = "Owner";
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: EdgeInsets.only(right: type != "Bank Auction" ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.divider,
                      width: isSelected ? 1.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: isSelected ? Colors.white : AppColors.primary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        type,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white70 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        _buildSectionTitle("I am posting as"),
        const SizedBox(height: 10),
        Row(
          children: [
            {"role": "Owner", "icon": Icons.person_outline, "desc": "Individual"},
            {"role": "Agent", "icon": Icons.support_agent_outlined, "desc": "Broker"},
            {"role": "Builder", "icon": Icons.apartment_outlined, "desc": "Developer"},
            {"role": "Banker", "icon": Icons.account_balance_outlined, "desc": "Institution"},
          ].map((item) {
            final role = item["role"] as String;
            final icon = item["icon"] as IconData;
            final desc = item["desc"] as String;
            final isSelected = _userRole == role;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _userRole = role;
                    if (role == "Banker") {
                      _intent = "Bank Auction";
                    } else if (_intent == "Bank Auction") {
                      _intent = "Sell";
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: EdgeInsets.only(right: role != "Banker" ? 6 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF1E293B) : AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF1E293B) : AppColors.divider,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: isSelected ? const Color(0xFFFBBF24) : AppColors.primary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        role,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        desc,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: isSelected ? Colors.white60 : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        if (_intent == "Bank Auction" || _userRole == "Banker") ...[
          const SizedBox(height: 20),
          _buildSectionTitle("Asset Type to Auction"),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(
                    Icons.apartment_rounded,
                    size: 16,
                    color: _bankerAssetType == "Property" ? Colors.white : AppColors.primary,
                  ),
                  label: const Text("Property"),
                  selected: _bankerAssetType == "Property",
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _bankerAssetType == "Property" ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _bankerAssetType = "Property"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  showCheckmark: false,
                  avatar: Icon(
                    Icons.directions_car_rounded,
                    size: 16,
                    color: _bankerAssetType == "Vehicle" ? Colors.white : AppColors.primary,
                  ),
                  label: const Text("Vehicle"),
                  selected: _bankerAssetType == "Vehicle",
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _bankerAssetType == "Vehicle" ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _bankerAssetType = "Vehicle"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionTitle("Bank & Auction Details"),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBankerVehicle
                        ? "This seized vehicle will be listed in the Bank Auction Vehicles section."
                        : "This listing will be automatically featured in the Bank Auction Properties section.",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedBankName,
            decoration: const InputDecoration(
              labelText: "Select Bank *",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.account_balance, size: 20),
            ),
            items: _bankList.map((bank) {
              return DropdownMenuItem<String>(
                value: bank,
                child: Text(bank, style: const TextStyle(fontWeight: FontWeight.w600)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedBankName = val);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _auctionDateController,
            decoration: const InputDecoration(
              labelText: "Auction Date (e.g. 15 Nov 2026) *",
              hintText: "15 Nov 2026",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.calendar_month, size: 20),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _emdController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "EMD Amount (₹) *",
                    hintText: "e.g. 50,000",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: Icon(Icons.payments_outlined, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _branchController,
                  decoration: const InputDecoration(
                    labelText: "Bank Branch / Yard",
                    hintText: "e.g. Vesu Yard",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: Icon(Icons.storefront_outlined, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _borrowerNameController,
            decoration: const InputDecoration(
              labelText: "Borrower / NPA Case Name (Optional)",
              hintText: "e.g. Under Loan Recovery SARFAESI",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.badge_outlined, size: 20),
            ),
          ),
        ],

        const SizedBox(height: 20),

        if (isBankerVehicle) ...[
          // ================= VEHICLE POSTING FIELDS =================
          _buildSectionTitle("Vehicle Category"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ["Car / SUV", "Bike / Two Wheeler", "Scooter", "Commercial Truck", "Other"].map((cat) {
              final isSelected = _vehicleCategory == cat;
              return ChoiceChip(
                showCheckmark: false,
                label: Text(cat),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                onSelected: (_) => setState(() => _vehicleCategory = cat),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          _buildSectionTitle("Vehicle Make & Model"),
          const SizedBox(height: 8),
          TextField(
            controller: _vehicleModelController,
            decoration: const InputDecoration(
              labelText: "Vehicle Model & Variant *",
              hintText: "e.g. Toyota Fortuner 4x4 AT / Honda Activa 6G / Tata Prima Truck",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.directions_car, size: 20),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _vehicleMakeYearController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Model Year *",
                    hintText: "e.g. 2022",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: Icon(Icons.calendar_today, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _vehicleKmController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "KM Driven *",
                    hintText: "e.g. 35000",
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.white,
                    prefixIcon: Icon(Icons.speed, size: 18),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildSectionTitle("Ownership (Number of Owners)"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ["1st Owner", "2nd Owner", "3rd Owner", "4th+ Owner"].map((own) {
              final isSelected = _vehicleOwnerType == own;
              return ChoiceChip(
                showCheckmark: false,
                label: Text(own),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                onSelected: (_) => setState(() => _vehicleOwnerType = own),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          _buildSectionTitle("Fuel Type"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ["Diesel", "Petrol", "Electric (EV)", "CNG"].map((fuel) {
              final isSelected = _vehicleFuelType == fuel;
              return ChoiceChip(
                showCheckmark: false,
                label: Text(fuel),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                onSelected: (_) => setState(() => _vehicleFuelType = fuel),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          _buildSectionTitle("Transmission"),
          const SizedBox(height: 8),
          Row(
            children: ["Automatic", "Manual"].map((trans) {
              final isSelected = _vehicleTransmission == trans;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  showCheckmark: false,
                  label: Text(trans),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                  onSelected: (_) => setState(() => _vehicleTransmission = trans),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _vehicleRegNumberController,
            decoration: const InputDecoration(
              labelText: "Vehicle Registration Number (Optional)",
              hintText: "e.g. GJ-05-XX-XXXX",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.pin, size: 20),
            ),
          ),
          const SizedBox(height: 20),
        ] else ...[
          // ================= PROPERTY POSTING FIELDS =================
          _buildSectionTitle("Property Category"),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 16) / 3;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _subTypes.map((type) {
                  final isSelected = _subType == type;
                  IconData icon = Icons.apartment_rounded;
                  if (type.contains("House") || type.contains("Villa")) {
                    icon = Icons.home_rounded;
                  } else if (type.contains("Tenament")) {
                    icon = Icons.holiday_village_rounded;
                  } else if (type.contains("Plot") || type.contains("Land")) {
                    icon = Icons.crop_landscape_rounded;
                  } else if (type.contains("Commercial")) {
                    icon = Icons.storefront_rounded;
                  } else if (type.contains("Farm")) {
                    icon = Icons.agriculture_rounded;
                  }

                  return InkWell(
                    onTap: () => _onSubTypeSelected(type),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: itemWidth,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.divider,
                          width: isSelected ? 1.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icon,
                            size: 20,
                            color: isSelected ? Colors.white : AppColors.primary,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            type.split("/")[0].trim(),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 20),

          if (_subType.contains("Apartment") || _subType.contains("Villa") || _subType.contains("Tenament")) ...[
            _buildSectionTitle("Bedrooms (BHK)"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["1 RK", "1 BHK", "2 BHK", "3 BHK", "4 BHK", "5+ BHK"].map((bhk) {
                final isSelected = _selectedBhk == bhk;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(bhk),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                  onSelected: (_) => setState(() => _selectedBhk = bhk),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            _buildSectionTitle("Bathrooms & Balconies"),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedBathrooms,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: "Bathrooms",
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    items: ["1 Bath", "2 Baths", "3 Baths", "4+ Baths"]
                        .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBathrooms = v ?? "2 Baths"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedBalconies,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: "Balconies",
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    items: ["0 Balcony", "1 Balcony", "2 Balconies", "3+ Balconies"]
                        .map((b) => DropdownMenuItem(value: b, child: Text(b, style: const TextStyle(fontSize: 12))))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBalconies = v ?? "1 Balcony"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // If Row House or Independent House / Villa, show Plot Size (Dimensions) and Floor Structure (G+1, G+3 etc.)
            if (_subType.contains("House") || _subType.contains("Villa") || _subType.contains("Tenament")) ...[
              _buildSectionTitle("Plot Dimensions & Floor Structure"),
              const SizedBox(height: 4),
              const Text(
                "Enter plot dimensions (e.g. 12x38 ft, 20x40 ft) and number of floors (e.g. G+1, G+3).",
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _plotLengthController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: "Width / Front (Ft)",
                        hintText: "e.g. 12 or 20",
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.white,
                        prefixIcon: Icon(Icons.straighten, size: 18),
                      ),
                      onChanged: (_) {
                        final w = double.tryParse(_plotLengthController.text.trim()) ?? 0;
                        final l = double.tryParse(_plotWidthController.text.trim()) ?? 0;
                        if (w > 0 && l > 0) {
                          final totalSqft = (w * l).round();
                          _areaController.text = totalSqft.toString();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text("×", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _plotWidthController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: "Length / Depth (Ft)",
                        hintText: "e.g. 38 or 40",
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.white,
                        prefixIcon: Icon(Icons.straighten, size: 18),
                      ),
                      onChanged: (_) {
                        final w = double.tryParse(_plotLengthController.text.trim()) ?? 0;
                        final l = double.tryParse(_plotWidthController.text.trim()) ?? 0;
                        if (w > 0 && l > 0) {
                          final totalSqft = (w * l).round();
                          _areaController.text = totalSqft.toString();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedTotalFloors,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Structure",
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                      items: ["Ground Floor Only", "G + 1 (2 Floors)", "G + 2 (3 Floors)", "G + 3 (4 Floors)", "G + 4 (5 Floors)", "Basement + G + 3"]
                          .map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedTotalFloors = v ?? "G + 1 (2 Floors)"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedFacing,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Vastu Facing",
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                      items: ["East", "North", "North-East (Ishan)", "West", "South"]
                          .map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedFacing = v ?? "East"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRoadWidth,
                decoration: const InputDecoration(
                  labelText: "Road Facing Width",
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: AppColors.white,
                  prefixIcon: Icon(Icons.add_road, size: 18),
                ),
                items: ["20 Ft Internal Road", "24 Ft Road", "30 Ft Main Road", "40 Ft Wide Road", "60 Ft+ Commercial Road"]
                    .map((r) => DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 12))))
                    .toList(),
                onChanged: (v) => setState(() => _selectedRoadWidth = v ?? "30 Ft Main Road"),
              ),
            ],
            const SizedBox(height: 20),
          ] else if (_subType.contains("Commercial")) ...[
            _buildSectionTitle("Commercial Category"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["Office Space", "Retail Shop", "Showroom", "Warehouse / Godown", "Industrial Shed"].map((cat) {
                final isSelected = _selectedCommercialType == cat;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                  onSelected: (_) => setState(() => _selectedCommercialType = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ] else if (_subType.contains("Farm")) ...[
            _buildSectionTitle("Farmland Category"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["Agricultural Land", "Farmhouse Land", "NA Farm Plot", "Managed Farmland", "Orchard / Plantation"].map((cat) {
                final isSelected = _selectedFarmType == cat;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                  onSelected: (_) => setState(() => _selectedFarmType = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ] else if (_subType.contains("Plot") || _subType.contains("Land")) ...[
            _buildSectionTitle("Plot Category"),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ["Residential NA Plot", "Commercial Land", "Industrial Plot", "Gated Society Plot"].map((cat) {
                final isSelected = _selectedPlotType == cat;
                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                  onSelected: (_) => setState(() => _selectedPlotType = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ],

        _buildSectionTitle("Location Details"),
        const SizedBox(height: 8),
        TextField(
          controller: _cityController,
          decoration: const InputDecoration(
            labelText: "City *",
            border: OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(Icons.location_city, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _societyController,
          decoration: const InputDecoration(
            labelText: "Project / Building / Society Name *",
            hintText: "e.g. Green Valley, Shivalik Heights",
            border: OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(Icons.apartment, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _localityController,
          decoration: const InputDecoration(
            labelText: "Locality / Area",
            hintText: "e.g. Vesu, Adajan, Pal",
            border: OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(Icons.place_outlined, size: 20),
          ),
        ),
      ],
    );
  }

  // ================= STEP 2: Price & Area / Vehicle Specifications =================
  Widget _buildStep2() {
    final isBankerVehicle = (_userRole == "Banker" || _intent == "Bank Auction") && _bankerAssetType == "Vehicle";
    final isAuction = _intent == "Bank Auction" || _userRole == "Banker";
    final priceLabel = isAuction
        ? "Reserve Price (₹) *"
        : _intent == "Rent"
            ? "Expected Monthly Rent (₹) *"
            : "Expected Total Price (₹) *";
    final priceFormatted = _formatPriceHelper(_priceController.text);

    if (isBankerVehicle) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle("Vehicle Auction Pricing"),
          const SizedBox(height: 12),

          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            onChanged: (val) => setState(() {}),
            decoration: InputDecoration(
              labelText: priceLabel,
              hintText: "e.g. 14,50,000",
              border: const OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
            ),
          ),

          if (priceFormatted.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                "Amount: $priceFormatted",
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
              ),
            ),
          ],

          const SizedBox(height: 16),
          _buildSectionTitle("EMD Amount (Earnest Money Deposit)"),
          const SizedBox(height: 8),
          TextField(
            controller: _emdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "EMD Deposit (e.g. ₹ 1,45,000)",
              hintText: "e.g. 1,45,000",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.security, size: 20),
            ),
          ),

          const SizedBox(height: 20),
          _buildSectionTitle("Vehicle Features & Inspection Status"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              "Insurance Valid",
              "RC Book Available",
              "Loan NOC Available",
              "Tyres Good Condition",
              "Key Available",
              "Yard Inspection Allowed",
              "Battery Good",
              "Clean Chasis"
            ].map((feat) {
              final isSelected = _selectedAmenities.contains(feat);
              return ChoiceChip(
                showCheckmark: true,
                label: Text(feat),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedAmenities.add(feat);
                    } else {
                      _selectedAmenities.remove(feat);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Property Size & Area"),
        const SizedBox(height: 4),
        Text(
          _subType.contains("Farm")
              ? "Specify farm size in Vigha, Acre, Guntha, or Hectare as per land revenue record."
              : _subType.contains("Plot")
                  ? "Specify plot size in Var (Sq.Yard), Sq.Ft, or Vigha."
                  : "Specify carpet area, built-up, or super built-up area in Sq.Ft or Var.",
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),

        // 1. Area Type Selection Chips (Carpet, Built-up, Super Built-up, Total Plot)
        const Text(
          "Area Type:",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _availableAreaTypes.map((type) {
            final isSelected = _selectedAreaType == type;
            return ChoiceChip(
              showCheckmark: false,
              label: Text(type),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
              onSelected: (_) => setState(() => _selectedAreaType = type),
            );
          }).toList(),
        ),

        const SizedBox(height: 14),

        // 2. Unit Selection Chips (Vigha, Acre, Guntha, Hectare, Var, Sq.Ft, Sq.Meter, Foot)
        const Text(
          "Unit of Measurement:",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: _availableAreaUnits.map((unit) {
            final isSelected = _selectedAreaUnit == unit;
            return ChoiceChip(
              showCheckmark: false,
              label: Text(unit),
              selected: isSelected,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 11.5,
              ),
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
              onSelected: (_) => setState(() => _selectedAreaUnit = unit),
            );
          }).toList(),
        ),

        const SizedBox(height: 14),

        // 3. Area Input Field with Dynamic Label & Unit
        TextField(
          controller: _areaController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: "$_selectedAreaType ($_selectedAreaUnit) *",
            hintText: _selectedAreaUnit == "Vigha" || _selectedAreaUnit == "Acre" || _selectedAreaUnit == "Hectare"
                ? "e.g. 2.5"
                : _selectedAreaUnit == "Var (Sq.Yard)"
                    ? "e.g. 150"
                    : "e.g. 1250",
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(
              _subType.contains("Farm")
                  ? Icons.landscape_outlined
                  : _subType.contains("Plot")
                      ? Icons.straighten_outlined
                      : Icons.square_foot,
              size: 20,
            ),
          ),
        ),

        // Dynamic Conversion Info Note
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _selectedAreaUnit == "Vigha"
                      ? "May vary state wise (only for vigha)"
                      : _selectedAreaUnit == "Acre"
                          ? "1 Acre = 43,560 sq.ft (40 Gunthas / ~2.5 Vighas)"
                          : _selectedAreaUnit == "Guntha"
                              ? "1 Guntha = 1,089 sq.ft (121 Var / Sq.Yard)"
                              : _selectedAreaUnit == "Hectare"
                                  ? "1 Hectare = 2.47 Acres (10,000 Sq.Meters)"
                                  : _selectedAreaUnit == "Var (Sq.Yard)"
                                      ? "1 Var (Sq.Yard) = 9 sq.ft (0.836 Sq.Meter)"
                                      : _selectedAreaUnit == "Sq.Meter"
                                          ? "1 Sq.Meter ≈ 10.76 sq.ft"
                                          : _selectedAreaUnit == "Foot"
                                              ? "Linear running feet measurement"
                                              : "Standard area measurement in square feet",
                  style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),

        if (!_subType.contains("Farm") && !_subType.contains("Plot")) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _includeSuperArea,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _includeSuperArea = val ?? false),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "Also specify Super Built-up Area",
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          if (_includeSuperArea) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _superAreaController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Super Built-up Area (Sq.Ft)",
                hintText: "e.g. 1580",
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppColors.white,
                prefixIcon: Icon(Icons.architecture_outlined, size: 20),
              ),
            ),
          ],
        ],

        const SizedBox(height: 20),

        _buildSectionTitle(priceLabel),
        const SizedBox(height: 8),
        TextField(
          controller: _priceController,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: priceLabel,
            hintText: isAuction
                ? "e.g. 8500000"
                : _intent == "Rent"
                    ? "e.g. 25000"
                    : "e.g. 7500000",
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: const Icon(Icons.currency_rupee, size: 20),
          ),
        ),

        if (priceFormatted.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              "Amount: $priceFormatted",
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
            ),
          ),
        ],

        if (isAuction) ...[
          const SizedBox(height: 16),
          _buildSectionTitle("EMD Amount (Earnest Money Deposit)"),
          const SizedBox(height: 8),
          TextField(
            controller: _emdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "EMD Deposit (e.g. 10% of Reserve Price)",
              hintText: "e.g. ₹ 8.5 Lakhs",
              border: OutlineInputBorder(),
              filled: true,
              fillColor: AppColors.white,
              prefixIcon: Icon(Icons.security, size: 20),
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _isNegotiable,
                activeColor: AppColors.primary,
                onChanged: (val) => setState(() => _isNegotiable = val ?? true),
              ),
              const Text("Price is Negotiable", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ),
        ],

        if (!_subType.contains("Farm") && !_subType.contains("Plot")) ...[
          const SizedBox(height: 16),
          _buildSectionTitle("Furnishing Status"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ["Unfurnished", "Semi-Furnished", "Fully Furnished"].map((f) {
              final isSelected = _furnishing == f;
              return ChoiceChip(
                showCheckmark: false,
                label: Text(f),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                onSelected: (_) => setState(() => _furnishing = f),
              );
            }).toList(),
          ),
        ],

        const SizedBox(height: 20),

        // Amenities Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle("Property Amenities"),
            Row(
              children: [
                if (_selectedAmenities.isNotEmpty)
                  InkWell(
                    onTap: () => setState(() => _selectedAmenities.clear()),
                    borderRadius: BorderRadius.circular(4),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Text("Clear All", style: TextStyle(fontSize: 11, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    "${_selectedAmenities.length} Selected",
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          "Select amenities available at your property or tap '+ Add Other' to add custom amenities.",
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // Prominent "+ Add Other" Action Chip
            ActionChip(
              avatar: const Icon(Icons.add_circle, color: Colors.white, size: 16),
              label: const Text("+ Add Other"),
              labelStyle: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onPressed: _showAddCustomAmenityDialog,
            ),

            // Context-Aware Property Amenities
            ..._currentAmenities.map((amenity) {
              final name = amenity["name"] as String;
              final icon = amenity["icon"] as IconData;
              final isSelected = _selectedAmenities.contains(name);

              return FilterChip(
                showCheckmark: false,
                avatar: Icon(
                  isSelected ? Icons.check_circle_rounded : icon,
                  size: 16,
                  color: isSelected ? Colors.white : AppColors.primary,
                ),
                label: Text(name),
                selected: isSelected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : AppColors.divider,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedAmenities.add(name);
                    } else {
                      _selectedAmenities.remove(name);
                    }
                  });
                },
              );
            }),

            // Custom Amenities Added By User
            ..._customAmenities.map((name) {
              final isSelected = _selectedAmenities.contains(name);

              return InputChip(
                showCheckmark: false,
                avatar: Icon(
                  isSelected ? Icons.check_circle_rounded : Icons.star_rounded,
                  size: 16,
                  color: isSelected ? Colors.white : Colors.deepPurple,
                ),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withValues(alpha: 0.25) : Colors.deepPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "Custom",
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                selectedColor: Colors.deepPurple,
                backgroundColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: isSelected ? Colors.deepPurple : Colors.deepPurple.withValues(alpha: 0.4),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedAmenities.add(name);
                    } else {
                      _selectedAmenities.remove(name);
                    }
                  });
                },
                onDeleted: () => _removeCustomAmenity(name),
                deleteIcon: Icon(
                  Icons.close,
                  size: 14,
                  color: isSelected ? Colors.white70 : AppColors.textSecondary,
                ),
              );
            }),
          ],
        ),
      ],
    );
  }

  // ================= STEP 3: Photos & Contact =================
  Widget _buildStep3() {
    final isBankerVehicle = (_userRole == "Banker" || _intent == "Bank Auction") && _bankerAssetType == "Vehicle";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle(isBankerVehicle ? "Vehicle Photos (Max $_maxPhotos)" : "Property Photos (Max $_maxPhotos)"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _uploadedPhotos.length == _maxPhotos
                    ? Colors.green.withValues(alpha: 0.12)
                    : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                "${_uploadedPhotos.length}/$_maxPhotos Photos",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _uploadedPhotos.length == _maxPhotos ? Colors.green.shade800 : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          "Upload up to 4 high-quality photos. Slot 1 will be displayed as your Property Cover Photo.",
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 14),

        // 4 Dedicated Photo Slots Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: _maxPhotos,
          itemBuilder: (context, slotIndex) {
            final hasPhoto = slotIndex < _uploadedPhotos.length;

            if (hasPhoto) {
              final photo = _uploadedPhotos[slotIndex];
              final name = photo["name"] ?? "Room $slotIndex";
              final imagePath = photo["image"] ?? "assets/images/home1.jpg";
              final isCover = slotIndex == 0;

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCover ? AppColors.primary : AppColors.divider,
                    width: isCover ? 2 : 1,
                  ),
                  boxShadow: AppColors.softShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.black54, Colors.transparent, Colors.black87],
                            stops: [0.0, 0.4, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      // Cover or Slot Badge on Top Left
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isCover ? AppColors.primary : Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isCover ? "COVER PHOTO" : "PHOTO ${slotIndex + 1}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                      // Action buttons on Top Right: Edit Label & Delete
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _renamePhoto(slotIndex),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit, color: Colors.white, size: 12),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              onTap: () => _removePhoto(slotIndex),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Label on Bottom
                      Positioned(
                        bottom: 6,
                        left: 6,
                        right: 6,
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              // Empty Slot for Seller to Upload
              final isNextSlot = slotIndex == _uploadedPhotos.length;
              return InkWell(
                onTap: _addSellerPhoto,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isNextSlot ? AppColors.primary.withValues(alpha: 0.04) : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isNextSlot ? AppColors.primary : AppColors.divider,
                      style: BorderStyle.solid,
                      width: isNextSlot ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isNextSlot ? AppColors.primary.withValues(alpha: 0.1) : AppColors.divider.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_a_photo_outlined,
                          size: 24,
                          color: isNextSlot ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        slotIndex == 0 ? "+ Add Cover Photo" : "+ Add Photo ${slotIndex + 1}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isNextSlot ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        slotIndex == 0 ? "Required" : "Optional",
                        style: TextStyle(
                          fontSize: 9.5,
                          color: slotIndex == 0 ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),

        const SizedBox(height: 24),

        _buildSectionTitle("Contact Details for Inquiries"),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: "Direct Contact Mobile Number *",
            hintText: "10-digit mobile number",
            border: OutlineInputBorder(),
            filled: true,
            fillColor: AppColors.white,
            prefixIcon: Icon(Icons.phone, size: 20),
          ),
        ),

        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: _agreedToTerms,
              activeColor: AppColors.primary,
              onChanged: (val) => setState(() => _agreedToTerms = val ?? true),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  "I confirm that the above details are authentic and I am authorized to list this property.",
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    );
  }

  Widget _buildBottomButtons(Size size) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _prevStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Back"),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                _currentStep == 2 ? "Submit & Publish Property" : "Next Step",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _auctionDateController.dispose();
    _emdController.dispose();
    _borrowerNameController.dispose();
    _branchController.dispose();
    _cityController.dispose();
    _societyController.dispose();
    _localityController.dispose();
    _priceController.dispose();
    _areaController.dispose();
    _superAreaController.dispose();
    _phoneController.dispose();
    _vehicleModelController.dispose();
    _vehicleKmController.dispose();
    _vehicleMakeYearController.dispose();
    _vehicleRegNumberController.dispose();
    super.dispose();
  }
}

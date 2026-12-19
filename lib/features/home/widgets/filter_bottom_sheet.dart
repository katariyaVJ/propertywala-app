import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class FilterBottomSheet extends StatefulWidget {
  final String initialIntent; // "Buy" or "Rent"
  final String? initialBhk;
  final String? initialPostedBy;
  final bool lockIntent; // When true, locks the screen strictly to Buy or Rent

  const FilterBottomSheet({
    super.key,
    this.initialIntent = "Buy",
    this.initialBhk,
    this.initialPostedBy,
    this.lockIntent = false,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  // 1. Intent (Buy, Rent, Commercial)
  late String _intent;

  // 2. Multi-Select BHK
  final Set<String> _selectedBhks = {};

  // 3. Property Types with Icons
  final Set<String> _selectedTypes = {"All"};

  // 4. Budget Dual Range Slider (Price in Lakhs for Buy, in Thousands for Rent)
  // Buy: 5 Lakhs to 500 Lakhs (5 Cr+)
  RangeValues _buyPriceRange = const RangeValues(15, 250);
  // Rent: 5k to 150k
  RangeValues _rentPriceRange = const RangeValues(10, 60);

  // Quick preset chips
  String _selectedBudgetPreset = "All";

  // 5. Posted By (Zero Brokerage Focus)
  String _postedBy = "All";

  // 6. Furnishing
  String _furnishing = "Any";

  // 7. Construction / Possession Status
  String _possession = "Any";

  // Commercial / Land Specific Metrics
  String _commercialSpaceType = "Any";
  String _landSuitability = "Any";

  final List<String> _allBhks = ["1 RK", "1 BHK", "2 BHK", "3 BHK", "4 BHK", "5+ BHK"];

  final List<Map<String, dynamic>> _allTypesWithIcons = [
    {"name": "All", "icon": Icons.select_all_rounded},
    {"name": "Apartment / Flat", "icon": Icons.apartment},
    {"name": "Independent House / Villa", "icon": Icons.villa_outlined},
    {"name": "Tenament / Row House", "icon": Icons.home_work_outlined},
    {"name": "Farm House / Land", "icon": Icons.agriculture_outlined},
    {"name": "Plot / NA Land", "icon": Icons.landscape_outlined},
    {"name": "Commercial Office", "icon": Icons.business_center_outlined},
    {"name": "Shop / Showroom", "icon": Icons.storefront_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _intent = widget.initialIntent;
    if (widget.initialBhk != null && widget.initialBhk != "All") {
      _selectedBhks.add(widget.initialBhk!);
    }
    if (widget.initialPostedBy != null && widget.initialPostedBy != "All") {
      _postedBy = widget.initialPostedBy!;
    }
  }

  void _resetAll() {
    setState(() {
      _intent = widget.initialIntent;
      _selectedBhks.clear();
      _selectedTypes.clear();
      _selectedTypes.add("All");
      _buyPriceRange = const RangeValues(15, 250);
      _rentPriceRange = const RangeValues(10, 60);
      _selectedBudgetPreset = "All";
      _postedBy = "All";
      _furnishing = "Any";
      _possession = "Any";
      _commercialSpaceType = "Any";
      _landSuitability = "Any";
    });
  }

  int get _activeFilterCount {
    int count = 0;
    if (_selectedBhks.length != 1 || !_selectedBhks.contains("2 BHK")) count++;
    if (_selectedTypes.length != 1 || !_selectedTypes.contains("Apartment / Flat")) count++;
    if (_selectedBudgetPreset != "All") count++;
    if (_postedBy != "All") count++;
    if (_furnishing != "Any") count++;
    if (_possession != "Any") count++;
    return count;
  }

  bool get _shouldShowBhkFilter {
    // If user selected "All", check if they explicitly narrowed to non-bhk types
    if (_selectedTypes.contains("All")) return true;
    final residentialTypes = {"Apartment / Flat", "Independent House / Villa", "Tenament / Row House"};
    return _selectedTypes.any((t) => residentialTypes.contains(t));
  }

  bool get _shouldShowCommercialMetrics {
    return _selectedTypes.contains("Commercial Office") || _selectedTypes.contains("Shop / Showroom");
  }

  bool get _shouldShowLandMetrics {
    return _selectedTypes.contains("Plot / NA Land") || _selectedTypes.contains("Farm House / Land");
  }

  // Live estimated properties count for the dynamic action button
  int get _estimatedCount {
    int count = 28;
    if (_selectedBhks.isNotEmpty) count = (count * 0.7).round();
    if (_selectedTypes.length <= 2) count = (count * 0.8).round();
    if (_postedBy == "Owner") count = (count * 0.6).round();
    return count.clamp(3, 45);
  }

  String _formatBuyPrice(double lakhs) {
    if (lakhs >= 100) {
      final cr = lakhs / 100;
      return "₹ ${cr.toStringAsFixed(cr.truncateToDouble() == cr ? 0 : 2)} Cr";
    }
    return "₹ ${lakhs.round()} L";
  }

  String _formatRentPrice(double thousand) {
    return "₹ ${thousand.round()}k";
  }

  void _applyFilters() {
    Navigator.pop(context, {
      "intent": _intent,
      "bhks": _selectedBhks.toList(),
      "bhk": _selectedBhks.isNotEmpty ? _selectedBhks.first : "All",
      "types": _selectedTypes.toList(),
      "buyMinPrice": _buyPriceRange.start,
      "buyMaxPrice": _buyPriceRange.end,
      "rentMinPrice": _rentPriceRange.start,
      "rentMaxPrice": _rentPriceRange.end,
      "postedBy": _postedBy,
      "furnishing": _furnishing,
      "possession": _possession,
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final activeCount = _activeFilterCount;
    final isRent = _intent == "Rent";

    return Container(
      height: size.height * 0.82,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Indicator
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      widget.lockIntent
                          ? (_intent == "Rent" ? "Filter Rental Properties" : "Filter Properties to Buy")
                          : "Filter Properties",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (activeCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$activeCount Active",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: _resetAll,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Color(0xFFFFCDD2)),
                    backgroundColor: const Color(0xFFFFEBEE),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.restart_alt_rounded, size: 18, color: Colors.redAccent),
                  label: const Text(
                    "Reset",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),

          // Scrollable Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                // 1. Transaction Type (Hidden or Locked when lockIntent is true)
                if (!widget.lockIntent) ...[
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        _buildIntentTab("Buy", Icons.home_rounded),
                        _buildIntentTab("Rent", Icons.key_rounded),
                        _buildIntentTab("Commercial", Icons.business_center_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _intent == "Rent" ? Icons.key_outlined : Icons.shopping_bag_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _intent == "Rent"
                                ? "Browsing Verified Properties for Rent"
                                : "Browsing Verified Properties for Buying / Sale",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                // 2. Property Sub-types with Visual Icons (First & Foremost)
                _buildSectionHeader("Property Category & Type", "(Tap to select)"),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _allTypesWithIcons.map((type) {
                    final typeName = type["name"] as String;
                    final icon = type["icon"] as IconData;
                    final isSelected = _selectedTypes.contains(typeName);

                    return FilterChip(
                      showCheckmark: false,
                      avatar: Icon(
                        icon,
                        size: 16,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                      label: Text(typeName),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.divider,
                        width: isSelected ? 1.5 : 1.0,
                      ),
                      onSelected: (val) {
                        setState(() {
                          if (typeName == "All") {
                            _selectedTypes.clear();
                            _selectedTypes.add("All");
                          } else {
                            _selectedTypes.remove("All");
                            if (val) {
                              _selectedTypes.add(typeName);
                            } else {
                              _selectedTypes.remove(typeName);
                              if (_selectedTypes.isEmpty) {
                                _selectedTypes.add("All");
                              }
                            }
                          }
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 22),

                // 3. Price Range (Budget)
                _buildSectionHeader(
                  isRent ? "Monthly Rent Budget" : "Purchase Price Budget",
                  isRent
                      ? "${_formatRentPrice(_rentPriceRange.start)} - ${_formatRentPrice(_rentPriceRange.end)} / mo"
                      : "${_formatBuyPrice(_buyPriceRange.start)} - ${_formatBuyPrice(_buyPriceRange.end)}",
                ),
                const SizedBox(height: 10),

                // Price display badge container
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("MINIMUM", style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(
                            isRent ? _formatRentPrice(_rentPriceRange.start) : _formatBuyPrice(_buyPriceRange.start),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                          ),
                        ],
                      ),
                      Container(height: 24, width: 1, color: AppColors.divider),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text("MAXIMUM", style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(
                            isRent
                                ? (_rentPriceRange.end >= 150 ? "₹ 1.5 Lakh+" : _formatRentPrice(_rentPriceRange.end))
                                : (_buyPriceRange.end >= 500 ? "₹ 5 Cr+" : _formatBuyPrice(_buyPriceRange.end)),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // Range Slider
                RangeSlider(
                  values: isRent ? _rentPriceRange : _buyPriceRange,
                  min: isRent ? 5 : 5,
                  max: isRent ? 150 : 500,
                  divisions: isRent ? 29 : 99,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.divider,
                  onChanged: (values) {
                    setState(() {
                      if (isRent) {
                        _rentPriceRange = values;
                      } else {
                        _buyPriceRange = values;
                      }
                      _selectedBudgetPreset = "Custom";
                    });
                  },
                ),

                // Quick Budget Preset Chips
                if (isRent) _buildRentBudgetPresets() else _buildBuyBudgetPresets(),

                // 4. BHK Configuration (Only shown when property type includes residential buildings)
                if (_shouldShowBhkFilter) ...[
                  const SizedBox(height: 22),
                  _buildSectionHeader("Bedrooms (BHK)", "(Residential flats & villas)"),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allBhks.map((bhk) {
                      final isSelected = _selectedBhks.contains(bhk);
                      return FilterChip(
                        showCheckmark: false,
                        label: Text(bhk),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.divider,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedBhks.add(bhk);
                            } else {
                              _selectedBhks.remove(bhk);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],

                // Commercial Metrics (when Commercial Office/Shop is selected)
                if (_shouldShowCommercialMetrics) ...[
                  const SizedBox(height: 22),
                  _buildSectionHeader("Commercial Space Type", ""),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ["Any", "Bare Shell", "Warm Shell", "Fully Furnished / Fitted"].map((st) {
                      final isSelected = _commercialSpaceType == st;
                      return ChoiceChip(
                        showCheckmark: false,
                        label: Text(st),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                        onSelected: (_) => setState(() => _commercialSpaceType = st),
                      );
                    }).toList(),
                  ),
                ],

                // Land / Farmland Metrics (when Plot or Farmland is selected)
                if (_shouldShowLandMetrics) ...[
                  const SizedBox(height: 22),
                  _buildSectionHeader("Land Title & Purpose", ""),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: ["Any", "NA Approved Plot", "Agricultural Farmland", "Gated Society Plot"].map((lt) {
                      final isSelected = _landSuitability == lt;
                      return ChoiceChip(
                        showCheckmark: false,
                        label: Text(lt),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                        onSelected: (_) => setState(() => _landSuitability = lt),
                      );
                    }).toList(),
                  ),
                ],

                const SizedBox(height: 22),

                // 5. Listed By (Zero Brokerage Focus)
                _buildSectionHeader("Posted By", "(Select Owner for 0 Brokerage)"),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ["All", "Owner", "Builder", "Verified Agent"].map((source) {
                    final isSelected = _postedBy == source;
                    return ChoiceChip(
                      showCheckmark: false,
                      avatar: source == "Owner"
                          ? Icon(Icons.savings_outlined, size: 16, color: isSelected ? Colors.white : Colors.green)
                          : null,
                      label: Text(source == "Owner" ? "Owner (Zero Brokerage)" : source),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                      onSelected: (_) => setState(() => _postedBy = source),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 22),

                // 6. Furnishing Status
                _buildSectionHeader("Furnishing Status", ""),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ["Any", "Unfurnished", "Semi-Furnished", "Fully Furnished"].map((f) {
                    final isSelected = _furnishing == f;
                    return ChoiceChip(
                      showCheckmark: false,
                      label: Text(f),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.white,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                      ),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                      onSelected: (_) => setState(() => _furnishing = f),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 22),

                // 7. Construction Status (For Buy)
                if (!isRent) ...[
                  _buildSectionHeader("Construction Status", ""),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ["Any", "Ready to Move", "Under Construction", "New Launch"].map((p) {
                      final isSelected = _possession == p;
                      return ChoiceChip(
                        showCheckmark: false,
                        label: Text(p),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                        onSelected: (_) => setState(() => _possession = p),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),

          // Bottom Action Sticky Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.divider)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      "Show $_estimatedCount Properties",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntentTab(String title, IconData icon) {
    final isSelected = _intent == title;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _intent = title),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: isSelected ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
      ],
    );
  }

  Widget _buildBuyBudgetPresets() {
    final presets = [
      {"label": "Under 50L", "range": const RangeValues(5, 50)},
      {"label": "50L - 1Cr", "range": const RangeValues(50, 100)},
      {"label": "1Cr - 2Cr", "range": const RangeValues(100, 200)},
      {"label": "2Cr - 5Cr+", "range": const RangeValues(200, 500)},
    ];

    return Wrap(
      spacing: 6,
      children: presets.map((preset) {
        final label = preset["label"] as String;
        final range = preset["range"] as RangeValues;
        final isSelected = _selectedBudgetPreset == label;

        return ActionChip(
          label: Text(label),
          backgroundColor: isSelected ? const Color(0xFF3B1E7B).withValues(alpha: 0.12) : AppColors.background,
          labelStyle: TextStyle(
            fontSize: 11,
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
          onPressed: () {
            setState(() {
              _selectedBudgetPreset = label;
              _buyPriceRange = range;
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildRentBudgetPresets() {
    final presets = [
      {"label": "Under 15k", "range": const RangeValues(5, 15)},
      {"label": "15k - 30k", "range": const RangeValues(15, 30)},
      {"label": "30k - 50k", "range": const RangeValues(30, 50)},
      {"label": "50k+", "range": const RangeValues(50, 150)},
    ];

    return Wrap(
      spacing: 6,
      children: presets.map((preset) {
        final label = preset["label"] as String;
        final range = preset["range"] as RangeValues;
        final isSelected = _selectedBudgetPreset == label;

        return ActionChip(
          label: Text(label),
          backgroundColor: isSelected ? const Color(0xFF3B1E7B).withValues(alpha: 0.12) : AppColors.background,
          labelStyle: TextStyle(
            fontSize: 11,
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
          onPressed: () {
            setState(() {
              _selectedBudgetPreset = label;
              _rentPriceRange = range;
            });
          },
        );
      }).toList(),
    );
  }
}

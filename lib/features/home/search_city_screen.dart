import 'dart:async';
import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/location_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/property_list_screen.dart';

class SearchCityScreen extends StatefulWidget {
  final String? initialCity;
  const SearchCityScreen({super.key, this.initialCity});

  @override
  State<SearchCityScreen> createState() => _SearchCityScreenState();
}

class _SearchCityScreenState extends State<SearchCityScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedCity;
  String _searchQuery = "";
  List<LocationSuggestion> _suggestions = [];
  bool _isLoading = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.initialCity ?? "Surat";
    _loadInitialCityFamousLocalities();
  }

  void _loadInitialCityFamousLocalities() {
    setState(() {
      _suggestions = LocationService.getFamousLocalities(_selectedCity)
          .map(
            (loc) => LocationSuggestion(
              title: loc,
              subtitle: "Famous Locality in $_selectedCity, Gujarat",
              city: _selectedCity,
              locality: loc,
              type: "locality",
              isFamous: true,
            ),
          )
          .toList();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    setState(() {
      _searchQuery = val;
    });

    _debounceTimer?.cancel();

    if (val.trim().isEmpty) {
      _loadInitialCityFamousLocalities();
      return;
    }

    // 250ms debounce for ultra-smooth typing & network conservation
    _debounceTimer = Timer(const Duration(milliseconds: 250), () async {
      if (!mounted) return;
      setState(() => _isLoading = true);
      final results = await LocationService.search(val);

      if (mounted) {
        setState(() {
          _suggestions = results;
          _isLoading = false;
        });
      }
    });
  }

  void _onCityPicked(String cityName) {
    Navigator.pop(context, cityName);
  }

  void _onAreaPicked(String cityName, String areaName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyListScreen(
          title: "Properties in $areaName, $cityName",
          locality: "$areaName, $cityName",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSearching = _searchQuery.trim().isNotEmpty;
    final famousInSelected = LocationService.getFamousLocalities(_selectedCity);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: "Type city or area (e.g. Vesu, Adajan, Pal)...",
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.search, color: AppColors.primary, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged("");
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: _onSearchChanged,
          ),
        ),
      ),
      body: SafeArea(
        child: isSearching
            ? _buildSearchResultsView(size)
            : _buildDefaultCityBrowseView(size, famousInSelected),
      ),
    );
  }

  // ================= 1. SEARCH RESULTS VIEW =================
  Widget _buildSearchResultsView(Size size) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_suggestions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.location_off_outlined, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 14),
              Text(
                "No results for '$_searchQuery'",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 6),
              const Text(
                "Try searching for popular areas like Vesu, Adajan, Bopal, Bandra, or Whitefield.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      itemCount: _suggestions.length,
      separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
      itemBuilder: (context, index) {
        final item = _suggestions[index];
        final isCity = item.type == "city";
        final isOsm = item.type == "osm_map";

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCity
                  ? AppColors.primary.withOpacity(0.12)
                  : isOsm
                      ? Colors.teal.withOpacity(0.12)
                      : AppColors.primaryLight.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCity
                  ? Icons.location_city_rounded
                  : isOsm
                      ? Icons.map_outlined
                      : Icons.place_outlined,
              color: isOsm ? Colors.teal : AppColors.primary,
              size: 20,
            ),
          ),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                ),
              ),
              if (item.isFamous) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "POPULAR",
                    style: TextStyle(color: Colors.green, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ] else if (isOsm) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "FREE MAP",
                    style: TextStyle(color: Colors.teal, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(
            item.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          trailing: const Icon(Icons.north_west, size: 16, color: AppColors.textSecondary),
          onTap: () {
            if (isCity) {
              _onCityPicked(item.city);
            } else {
              _onAreaPicked(item.city, item.locality ?? item.title);
            }
          },
        );
      },
    );
  }

  // ================= 2. DEFAULT BROWSE VIEW (City Selector & Famous Localities) =================
  Widget _buildDefaultCityBrowseView(Size size, List<String> famousInSelected) {
    return CustomScrollView(
      slivers: [
        // Popular Cities Bar
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Icon(Icons.trending_up, color: AppColors.primary, size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Select Current City",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: LocationService.popularCities.length,
                  itemBuilder: (context, index) {
                    final city = LocationService.popularCities[index];
                    final isSelected = city == _selectedCity;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(city),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _selectedCity = city;
                            });
                            _loadInitialCityFamousLocalities();
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Active City Selected Banner with "Choose Entire City" CTA
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.location_city, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Explore Entire $_selectedCity", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                          Text("Show all properties across ${_selectedCity.split(' ').first}", style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _onCityPicked(_selectedCity),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        elevation: 0,
                      ),
                      child: const Text("Select City", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Famous Locations in $_selectedCity",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary),
                    ),
                    Text(
                      "${famousInSelected.length} Localities",
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),

        // Grid of Famous Localities for the selected city
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.8,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final area = famousInSelected[index];
                return InkWell(
                  onTap: () => _onAreaPicked(_selectedCity, area),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.divider),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.place, color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                area,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.textPrimary),
                              ),
                              const Text(
                                "View Properties",
                                style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 10, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                );
              },
              childCount: famousInSelected.length,
            ),
          ),
        ),

        const SliverToBoxAdapter(
          child: SizedBox(height: 24),
        ),
      ],
    );
  }
}

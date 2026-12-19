import 'dart:convert';
import 'dart:io';

class LocationSuggestion {
  final String title; // e.g. "Vesu" or "Surat"
  final String subtitle; // e.g. "Surat, Gujarat, India"
  final String city; // e.g. "Surat"
  final String? locality; // e.g. "Vesu"
  final String type; // 'city', 'locality', 'osm_map'
  final bool isFamous;

  const LocationSuggestion({
    required this.title,
    required this.subtitle,
    required this.city,
    this.locality,
    required this.type,
    this.isFamous = false,
  });
}

class LocationService {
  // 1. Comprehensive Verified Indian Cities & Famous Micro-Localities Database
  static final Map<String, List<String>> _cityLocalities = {
    "Surat": [
      "Vesu",
      "Adajan",
      "Pal",
      "Piplod",
      "Althan",
      "Ghod Dod Road",
      "City Light",
      "VIP Road",
      "Dumas Road",
      "Varachha",
      "Katargam",
      "Jahangirpura",
      "Dindoli",
      "Athwa Lines",
      "Nanpura",
      "Bhatar",
      "Hazira Road",
      "Rander",
      "Amroli",
    ],
    "Ahmedabad": [
      "SG Highway",
      "Bopal",
      "Satellite",
      "Prahlad Nagar",
      "Vastrapur",
      "Bodakdev",
      "Thaltej",
      "Science City",
      "Chandkheda",
      "Navrangpura",
      "Shela",
      "South Bopal",
      "Gota",
      "Motera",
      "Maninagar",
      "Ghanshyam Nagar",
      "Sindhu Bhavan Road",
    ],
    "Vadodara": [
      "Alkapuri",
      "Gotri",
      "Vasna Road",
      "Manjalpur",
      "Akota",
      "Fatehgunj",
      "Karelibaug",
      "Sama",
      "Sun Pharma Road",
      "Sevasi",
      "Bhayli",
      "Atladara",
    ],
    "Rajkot": [
      "Kalawad Road",
      "150 Feet Ring Road",
      "University Road",
      "Nana Mava",
      "Yagnik Road",
      "Amin Marg",
      "Raiya Road",
      "Mavdi",
      "Kotecha Chowk",
      "Madhapar",
    ],
    "Mumbai": [
      "Andheri West",
      "Bandra West",
      "Powai",
      "Worli",
      "Juhu",
      "South Mumbai",
      "Malad West",
      "Borivali West",
      "Thane West",
      "Navi Mumbai",
      "Goregaon East",
      "Kandivali West",
      "Dadar",
      "Chembur",
      "Ghatkopar",
      "Santacruz West",
    ],
    "Pune": [
      "Baner",
      "Wakad",
      "Hinjewadi",
      "Kharadi",
      "Viman Nagar",
      "Koregaon Park",
      "Kothrud",
      "Hadapsar",
      "Magarpatta",
      "Aundh",
      "Bavdhan",
      "Pimple Saudagar",
      "Ravet",
      "Balewadi",
    ],
    "Bangalore": [
      "Whitefield",
      "Indiranagar",
      "Koramangala",
      "HSR Layout",
      "Electronic City",
      "Sarjapur Road",
      "Marathahalli",
      "Bellandur",
      "JP Nagar",
      "Hebbal",
      "Yelahanka",
      "Bannerghatta Road",
      "Thanisandra",
    ],
    "Delhi / NCR": [
      "Sector 62, Noida",
      "Sector 150, Noida",
      "Sector 43, Noida",
      "Greater Noida West",
      "Golf Course Road, Gurgaon",
      "DLF Phase 5, Gurgaon",
      "Sohna Road, Gurgaon",
      "Dwarka, Delhi",
      "Vasant Kunj, Delhi",
      "Saket, Delhi",
      "Indirapuram, Ghaziabad",
    ],
    "Hyderabad": [
      "Gachibowli",
      "Hitec City",
      "Madhapur",
      "Kondapur",
      "Banjara Hills",
      "Jubilee Hills",
      "Kukatpally",
      "Miyapur",
      "Manikonda",
      "Financial District",
      "Tellapur",
    ],
    "Chennai": [
      "Anna Nagar",
      "T. Nagar",
      "Adyar",
      "Velachery",
      "OMR (Old Mahabalipuram Rd)",
      "Besant Nagar",
      "Nungambakkam",
      "Porur",
      "Guindy",
      "Mylapore",
      "Sholinganallur",
    ],
    "Kolkata": [
      "Salt Lake",
      "New Town",
      "Park Street",
      "Ballygunge",
      "Rajarhat",
      "Alipore",
      "Garia",
      "Behala",
      "Dum Dum",
      "EM Bypass",
    ],
    "Jaipur": [
      "C-Scheme",
      "Vaishali Nagar",
      "Malviya Nagar",
      "Mansarovar",
      "Tonk Road",
      "Jagatpura",
      "Raja Park",
      "Ajmer Road",
    ],
    "Indore": [
      "Vijay Nagar",
      "AB Road",
      "Palasia",
      "Super Corridor",
      "Nipania",
      "Rau",
      "Saket Nagar",
      "Mahalaxmi Nagar",
    ],
    "Lucknow": [
      "Gomti Nagar",
      "Hazratganj",
      "Indira Nagar",
      "Aliganj",
      "Mahanagar",
      "Sushant Golf City",
      "Gomti Nagar Extension",
    ],
    "Chandigarh": [
      "Sector 17",
      "Sector 35",
      "Sector 8",
      "Sector 9",
      "Mohali Sector 70",
      "Zirakpur",
      "Panchkula Sector 20",
    ],
    "Kochi": [
      "Kakkanad",
      "Marine Drive",
      "Edapally",
      "Panampilly Nagar",
      "Kadavanthra",
      "Aluva",
      "Kaloor",
    ],
    "Goa": [
      "Panaji",
      "Candolim",
      "Calangute",
      "Porvorim",
      "Margao",
      "Anjuna",
      "Assagao",
      "Vagator",
    ],
  };

  // 2. Inverse Index: Locality Name -> City (for instant sub-millisecond reverse matching)
  static final Map<String, String> _localityToCityMap = {};

  static bool _isInitialized = false;

  static void _initIndex() {
    if (_isInitialized) return;
    _cityLocalities.forEach((city, localities) {
      for (final loc in localities) {
        _localityToCityMap[loc.toLowerCase()] = city;
      }
    });
    _isInitialized = true;
  }

  /// Get list of supported popular cities
  static List<String> get popularCities => _cityLocalities.keys.toList();

  /// Get famous localities for a given city
  static List<String> getFamousLocalities(String city) {
    _initIndex();
    // Case-insensitive lookup
    for (final key in _cityLocalities.keys) {
      if (key.toLowerCase() == city.trim().toLowerCase()) {
        return _cityLocalities[key] ?? [];
      }
    }
    return _cityLocalities["Surat"]!;
  }

  /// Intelligent suggestions resolver:
  /// 1. Instant local offline lookup (matches city or area)
  /// 2. If user enters "Surat" -> shows Surat + all its famous locations
  /// 3. If user enters "Vesu" -> recognizes Vesu is in Surat and shows micro-locations
  /// 4. Live 100% Free Lifetime OpenStreetMap (Nominatim) fallback with zero API keys and 0 trial limits.
  static Future<List<LocationSuggestion>> search(String rawQuery) async {
    _initIndex();
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return [];

    final List<LocationSuggestion> results = [];
    final Set<String> seenKeys = {};

    void addResult(LocationSuggestion suggestion) {
      final key = "${suggestion.title}_${suggestion.city}".toLowerCase();
      if (!seenKeys.contains(key)) {
        seenKeys.add(key);
        results.add(suggestion);
      }
    }

    // A. Check if the query matches a CITY name (e.g. "surat", "mumbai")
    for (final cityEntry in _cityLocalities.entries) {
      final cityName = cityEntry.key;
      final localities = cityEntry.value;

      if (cityName.toLowerCase().startsWith(query) || cityName.toLowerCase() == query) {
        // 1. Add City as primary result
        addResult(
          LocationSuggestion(
            title: cityName,
            subtitle: "All Localities (${localities.length} Famous Areas)",
            city: cityName,
            type: "city",
            isFamous: true,
          ),
        );

        // 2. Add Top Famous Localities of this City immediately!
        for (final loc in localities.take(8)) {
          addResult(
            LocationSuggestion(
              title: loc,
              subtitle: "Famous Locality in $cityName, Gujarat",
              city: cityName,
              locality: loc,
              type: "locality",
              isFamous: true,
            ),
          );
        }
      }
    }

    // B. Check if the query matches an AREA / LOCALITY name (e.g. "vesu", "bopal", "andheri")
    for (final cityEntry in _cityLocalities.entries) {
      final cityName = cityEntry.key;
      final localities = cityEntry.value;

      for (final loc in localities) {
        if (loc.toLowerCase().contains(query)) {
          final isExact = loc.toLowerCase().startsWith(query);

          addResult(
            LocationSuggestion(
              title: loc,
              subtitle: "$cityName, India • Popular Verified Locality",
              city: cityName,
              locality: loc,
              type: "locality",
              isFamous: isExact,
            ),
          );

          // If exact match (e.g. "Vesu"), suggest famous sub-roads/corridors in that locality
          if (query == loc.toLowerCase()) {
            final subRoads = ["VIP Road", "Dumas Road", "Canal Corridor", "University Road"];
            for (final sub in subRoads) {
              addResult(
                LocationSuggestion(
                  title: "$sub, $loc",
                  subtitle: "$cityName, India • Prime Micro-Market",
                  city: cityName,
                  locality: "$loc ($sub)",
                  type: "locality",
                ),
              );
            }
          }
        }
      }
    }

    // C. 100% Free Lifetime OpenStreetMap (Nominatim) Fallback
    // Only call network if query has >= 3 chars and results are limited
    if (query.length >= 3 && results.length < 6) {
      try {
        final osmResults = await _fetchOpenStreetMap(query);
        for (final osm in osmResults) {
          addResult(osm);
        }
      } catch (_) {
        // Fallback silently without throwing errors to keep user experience smooth
      }
    }

    return results;
  }

  /// 100% Free Lifetime OpenStreetMap (Nominatim) geocoding.
  /// No API keys, no credit card, no 30-day expiration.
  static Future<List<LocationSuggestion>> _fetchOpenStreetMap(String query) async {
    final List<LocationSuggestion> osmList = [];
    HttpClient? client;

    try {
      client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 2);

      final encoded = Uri.encodeComponent("$query, India");
      final url = Uri.parse("https://nominatim.openstreetmap.org/search?q=$encoded&format=json&countrycodes=in&addressdetails=1&limit=4");

      final request = await client.getUrl(url);
      // Nominatim requires an identifiable User-Agent
      request.headers.set('User-Agent', 'Propertywala_RealEstate_App/1.0 (contact@propertywala.com)');

      final response = await request.close().timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final rawBody = await response.transform(utf8.decoder).join();
        final List<dynamic> data = jsonDecode(rawBody) as List<dynamic>;

        for (final item in data) {
          final displayName = item["display_name"] as String? ?? "";
          final address = item["address"] as Map<String, dynamic>? ?? {};

          final city = address["city"] ?? address["state_district"] ?? address["town"] ?? address["county"] ?? "India";
          final suburb = address["suburb"] ?? address["neighbourhood"] ?? address["residential"] ?? address["village"] ?? displayName.split(',').first;

          osmList.add(
            LocationSuggestion(
              title: suburb.toString(),
              subtitle: displayName,
              city: city.toString(),
              locality: suburb.toString(),
              type: "osm_map",
            ),
          );
        }
      }
    } catch (_) {
      // Ignore network errors gracefully
    } finally {
      client?.close();
    }

    return osmList;
  }
}

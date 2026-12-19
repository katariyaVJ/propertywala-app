import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/widgets/filter_bottom_sheet.dart';
import 'package:propertywala_app/features/home/widgets/property_card.dart';
import 'package:propertywala_app/features/property/property_details_screen.dart';

class MapSearchScreen extends StatefulWidget {
  final String initialCity;

  const MapSearchScreen({
    super.key,
    this.initialCity = "Mumbai",
  });

  @override
  State<MapSearchScreen> createState() => _MapSearchScreenState();
}

class _MapSearchScreenState extends State<MapSearchScreen> {
  int _selectedPropertyIndex = 0;
  bool _isDrawMode = false;
  final List<Offset> _drawnPoints = [];

  final List<Map<String, dynamic>> _mapProperties = [
    {
      "title": "3 BHK Luxury Apartment in Godrej Woods",
      "locality": "Sector 43, Noida",
      "price": "₹ 1.45 Cr",
      "pricePerSqft": "@ ₹ 8,500/sq.ft",
      "bhk": "3 BHK",
      "area": "1,700 sq.ft",
      "postedBy": "Owner",
      "x": 0.35,
      "y": 0.45,
    },
    {
      "title": "2 BHK Furnished Flat near Metro Station",
      "locality": "Andheri West, Mumbai",
      "price": "₹ 85 Lakhs",
      "pricePerSqft": "@ ₹ 11,200/sq.ft",
      "bhk": "2 BHK",
      "area": "760 sq.ft",
      "postedBy": "Verified Agent",
      "x": 0.65,
      "y": 0.38,
    },
    {
      "title": "4 BHK Independent Gated Villa",
      "locality": "Whitefield, Bangalore",
      "price": "₹ 2.80 Cr",
      "pricePerSqft": "@ ₹ 9,300/sq.ft",
      "bhk": "4 BHK",
      "area": "3,000 sq.ft",
      "postedBy": "Builder",
      "x": 0.48,
      "y": 0.62,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final selectedProp = _mapProperties[_selectedPropertyIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text("Map View - ${widget.initialCity}"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              _isDrawMode ? Icons.edit_off : Icons.gesture,
              color: _isDrawMode ? Colors.amber : AppColors.textPrimary,
            ),
            tooltip: _isDrawMode ? "Exit Draw Mode" : "Draw Search Area",
            onPressed: () {
              setState(() {
                _isDrawMode = !_isDrawMode;
                if (!_isDrawMode) _drawnPoints.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isDrawMode
                      ? "Draw with your finger on map to search inside area"
                      : "Switched back to Normal Pin Mode"),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const FilterBottomSheet(),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Visual Map Canvas Simulation (Grid with roads, parks & pin markers + Draw Overlay)
          GestureDetector(
            onPanStart: _isDrawMode
                ? (details) {
                    setState(() {
                      _drawnPoints.clear();
                      _drawnPoints.add(details.localPosition);
                    });
                  }
                : null,
            onPanUpdate: _isDrawMode
                ? (details) {
                    setState(() {
                      _drawnPoints.add(details.localPosition);
                    });
                  }
                : null,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: const Color(0xFFE5E9EC),
              child: CustomPaint(
                painter: _MapGridPainter(drawnPoints: _drawnPoints, isDrawing: _isDrawMode),
                child: Stack(
                  children: List.generate(_mapProperties.length, (index) {
                    final prop = _mapProperties[index];
                    final isSelected = _selectedPropertyIndex == index;
                    return Positioned(
                      left: size.width * (prop["x"] as double) - 40,
                      top: size.height * (prop["y"] as double) - 30,
                      child: GestureDetector(
                        onTap: () {
                          if (!_isDrawMode) {
                            setState(() => _selectedPropertyIndex = index);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? Colors.white : AppColors.primary,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.18),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on,
                                size: 14,
                                color: isSelected ? Colors.white : AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                prop["price"] as String,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),

          // Top Locality Count Pill & Mode Indicator
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isDrawMode ? Icons.gesture : Icons.apartment,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _drawnPoints.isNotEmpty
                                ? "Found ${_mapProperties.length} in Drawn Area"
                                : "${_mapProperties.length} Properties in this view",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text("List View", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                if (_isDrawMode) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.touch_app, color: Colors.white, size: 14),
                        const SizedBox(width: 6),
                        const Text(
                          "Draw a closed boundary with finger",
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        if (_drawnPoints.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => setState(() => _drawnPoints.clear()),
                            child: const Text("Clear", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ]
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Bottom Sliding Property Card Preview
          if (!_isDrawMode)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: PropertyCard(
                title: selectedProp["title"] as String,
                locality: selectedProp["locality"] as String,
                price: selectedProp["price"] as String,
                pricePerSqft: selectedProp["pricePerSqft"] as String,
                bhk: selectedProp["bhk"] as String,
                area: selectedProp["area"] as String,
                postedBy: selectedProp["postedBy"] as String,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PropertyDetailsScreen(
                        title: selectedProp["title"] as String,
                        locality: selectedProp["locality"] as String,
                        price: selectedProp["price"] as String,
                        pricePerSqft: selectedProp["pricePerSqft"] as String,
                        bhk: selectedProp["bhk"] as String,
                        area: selectedProp["area"] as String,
                        postedBy: selectedProp["postedBy"] as String,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final List<Offset> drawnPoints;
  final bool isDrawing;

  _MapGridPainter({this.drawnPoints = const [], this.isDrawing = false});

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 6;

    final highwayPaint = Paint()
      ..color = const Color(0xFFFFE082)
      ..strokeWidth = 10;

    // Draw simulated road lines
    canvas.drawLine(Offset(0, size.height * 0.35), Offset(size.width, size.height * 0.4), highwayPaint);
    canvas.drawLine(Offset(size.width * 0.45, 0), Offset(size.width * 0.5, size.height), highwayPaint);
    canvas.drawLine(Offset(0, size.height * 0.65), Offset(size.width, size.height * 0.6), roadPaint);
    canvas.drawLine(Offset(size.width * 0.2, 0), Offset(size.width * 0.25, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.75, 0), Offset(size.width * 0.7, size.height), roadPaint);

    // Simulated park patch
    final parkPaint = Paint()..color = const Color(0xFFC8E6C9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.05, size.height * 0.1, size.width * 0.25, size.height * 0.15),
        const Radius.circular(16),
      ),
      parkPaint,
    );

    // Draw custom user polygon if present
    if (drawnPoints.isNotEmpty) {
      final drawPath = Path();
      drawPath.moveTo(drawnPoints.first.dx, drawnPoints.first.dy);
      for (int i = 1; i < drawnPoints.length; i++) {
        drawPath.lineTo(drawnPoints[i].dx, drawnPoints[i].dy);
      }
      if (!isDrawing && drawnPoints.length > 2) {
        drawPath.close();
      }

      final polygonFillPaint = Paint()
        ..color = AppColors.primary.withOpacity(0.18)
        ..style = PaintingStyle.fill;

      final polygonStrokePaint = Paint()
        ..color = AppColors.primary
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(drawPath, polygonFillPaint);
      canvas.drawPath(drawPath, polygonStrokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) => true;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:propertywala_app/core/services/toast_service.dart';

class GalleryViewScreen extends StatefulWidget {
  final String propertyTitle;
  final int initialIndex;

  const GalleryViewScreen({
    super.key,
    required this.propertyTitle,
    this.initialIndex = 0,
  });

  @override
  State<GalleryViewScreen> createState() => _GalleryViewScreenState();
}

class _GalleryViewScreenState extends State<GalleryViewScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  final List<Map<String, String>> _photos = const [
    {
      "image": "assets/images/home1.jpg",
      "label": "Front Facade & Living Area",
      "tag": "Living Room",
    },
    {
      "image": "assets/images/home2.jpg",
      "label": "Master Bedroom & Balcony View",
      "tag": "Master Bedroom",
    },
    {
      "image": "assets/images/home3.jpg",
      "label": "Designer Kitchen & Dining",
      "tag": "Kitchen & Dining",
    },
    {
      "image": "assets/images/home4.jpg",
      "label": "Spacious Guest Bedroom & Hallway",
      "tag": "Guest Bedroom",
    },
    {
      "image": "assets/images/home5.jpg",
      "label": "Modern Architecture & Amenities View",
      "tag": "Exterior & View",
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _photos.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "${_currentIndex + 1} / ${_photos.length}",
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            tooltip: "Share Photo",
            onPressed: () {
              final currentPhoto = _photos[_currentIndex];
              final photoLabel = currentPhoto['label'] ?? 'Property View';
              final photoAsset = currentPhoto['image'] ?? '';
              Clipboard.setData(ClipboardData(
                text: "🏠 ${widget.propertyTitle} - Photo: $photoLabel ($photoAsset)",
              ));
              ToastService.success(
                "Photo details copied to clipboard!",
                context: context,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Current Tag Indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _photos[_currentIndex]["tag"]!,
                style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            const SizedBox(height: 12),

            // Fullscreen Image Carousel
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemCount: _photos.length,
                itemBuilder: (context, index) {
                  final photo = _photos[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: size.height * 0.52,
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            photo["image"]!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: Colors.grey.shade900,
                              child: const Center(
                                child: Icon(Icons.broken_image, size: 48, color: Colors.white38),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        photo["label"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Verified High-Resolution Photo",
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Bottom Thumbnails Bar
            Container(
              height: 75,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _photos.length,
                itemBuilder: (context, index) {
                  final isSelected = _currentIndex == index;
                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      width: 65,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Colors.amber : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.asset(
                          _photos[index]["image"]!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

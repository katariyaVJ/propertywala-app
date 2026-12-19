import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Lightweight in-memory image cache and dimension optimizer for Flutter.
/// Prevents memory bloat, avoids UI jank during scrolling, and manages decode sizes.
class AppImageCacheManager {
  AppImageCacheManager._();

  static final Map<String, Uint8List> _compressedMemoryCache = {};

  /// Configure image cache size limits on app startup
  static void initializeCache({int maxMegabytes = 100}) {
    PaintingBinding.instance.imageCache.maximumSizeBytes = maxMegabytes * 1024 * 1024;
    PaintingBinding.instance.imageCache.maximumSize = 1000;
  }

  /// Store pre-compressed image data in memory
  static void cacheImageBytes(String key, Uint8List bytes) {
    if (_compressedMemoryCache.length > 50) {
      _compressedMemoryCache.remove(_compressedMemoryCache.keys.first);
    }
    _compressedMemoryCache[key] = bytes;
  }

  /// Retrieve cached image bytes
  static Uint8List? getCachedImageBytes(String key) => _compressedMemoryCache[key];

  /// Clear in-memory caches
  static void clearCache() {
    _compressedMemoryCache.clear();
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }
}

/// Optimized Image widget with decode size optimization (cacheWidth/cacheHeight),
/// placeholder shimmer, and graceful fallback handling.
class OptimizedPropertyImage extends StatelessWidget {
  final String imagePath;
  final double height;
  final double width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;

  const OptimizedPropertyImage({
    super.key,
    required this.imagePath,
    required this.height,
    this.width = double.infinity,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate targeted decode width to prevent decoding 4K/Full-HD images in small list cards
    final targetedCacheWidth = (width == double.infinity) ? 800 : (width * 2).toInt();

    Widget imageWidget;
    if (imagePath.startsWith("http://") || imagePath.startsWith("https://")) {
      imageWidget = Image.network(
        imagePath,
        height: height,
        width: width,
        fit: fit,
        cacheWidth: targetedCacheWidth,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return child;
          }
          return placeholder ?? _buildFallback(context);
        },
        errorBuilder: (context, error, stackTrace) => _buildFallback(context),
      );
    } else {
      imageWidget = Image.asset(
        imagePath,
        height: height,
        width: width,
        fit: fit,
        cacheWidth: targetedCacheWidth,
        errorBuilder: (context, error, stackTrace) => _buildFallback(context),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _buildFallback(BuildContext context) {
    return Container(
      height: height,
      width: width,
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(
          Icons.apartment_rounded,
          size: 44,
          color: Color(0xFF94A3B8),
        ),
      ),
    );
  }
}


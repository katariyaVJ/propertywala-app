import 'package:flutter/material.dart';

class AppColors {
  // Brand Primary (Ultra-Modern Royal Imperial Purple / Deep Jamun & Electric Indigo)
  static const Color primary = Color(0xFF3B1E7B); // Luxurious Royal Imperial Purple
  static const Color primaryLight = Color(0xFF6D28D9); // Vibrant Electric Indigo Violet
  static const Color primaryDark = Color(0xFF1E1035); // Deep Midnight Obsidian
  static const Color primaryAccent = Color(0xFF8B5CF6); // Modern Neon Purple Glow

  // Backgrounds & Surfaces (Off-white / sleek modern SaaS canvas)
  static const Color background = Color(0xFFF8FAFC); // Clean Modern Slate Off-white
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A); // Deep Slate Black
  static const Color textSecondary = Color(0xFF64748B); // Slate Muted Gray
  static const Color textMuted = Color(0xFF94A3B8);

  // Borders & Dividers
  static const Color divider = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);

  // Functional & Semantic Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color gold = Color(0xFFD97706); // Luxury Champagne Amber-Gold

  // Brand Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3B1E7B), Color(0xFF6D28D9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient proGradient = LinearGradient(
    colors: [Color(0xFF2E1065), Color(0xFF7C3AED), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Reusable Compile-Time Constant Shadows (Zero Main-Thread GC Allocation)
  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x403B1E7B),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}

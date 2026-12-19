import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

enum BadgeType { verified, pro, owner, agent, builder, warning, success, error }

class AppBadge extends StatelessWidget {
  final String text;
  final BadgeType type;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.text,
    this.type = BadgeType.verified,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData? defaultIcon;

    switch (type) {
      case BadgeType.verified:
        bg = AppColors.success.withValues(alpha: 0.12);
        fg = AppColors.success;
        defaultIcon = Icons.verified;
        break;
      case BadgeType.pro:
        bg = AppColors.gold.withValues(alpha: 0.18);
        fg = const Color(0xFFB45309);
        defaultIcon = Icons.star;
        break;
      case BadgeType.owner:
        bg = AppColors.primary.withValues(alpha: 0.1);
        fg = AppColors.primary;
        defaultIcon = Icons.person;
        break;
      case BadgeType.agent:
        bg = AppColors.info.withValues(alpha: 0.12);
        fg = AppColors.info;
        defaultIcon = Icons.badge;
        break;
      case BadgeType.builder:
        bg = Colors.purple.withValues(alpha: 0.12);
        fg = Colors.purple;
        defaultIcon = Icons.apartment;
        break;
      case BadgeType.warning:
        bg = AppColors.warning.withValues(alpha: 0.15);
        fg = AppColors.warning;
        defaultIcon = Icons.warning_amber_rounded;
        break;
      case BadgeType.success:
        bg = AppColors.success.withValues(alpha: 0.12);
        fg = AppColors.success;
        defaultIcon = Icons.check_circle_outline;
        break;
      case BadgeType.error:
        bg = AppColors.error.withValues(alpha: 0.12);
        fg = AppColors.error;
        defaultIcon = Icons.cancel_outlined;
        break;
    }

    final activeIcon = icon ?? defaultIcon;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(activeIcon, color: fg, size: 12),
          const SizedBox(width: 4),
          Text(
            text.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

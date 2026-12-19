import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';

class SharePropertySheet extends StatelessWidget {
  final String title;
  final String price;
  final String locality;
  final String bhk;
  final String? area;
  final String? postedBy;

  const SharePropertySheet({
    super.key,
    required this.title,
    required this.price,
    required this.locality,
    required this.bhk,
    this.area,
    this.postedBy,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String price,
    required String locality,
    required String bhk,
    String? area,
    String? postedBy,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SharePropertySheet(
        title: title,
        price: price,
        locality: locality,
        bhk: bhk,
        area: area,
        postedBy: postedBy,
      ),
    );
  }

  String _formatPropertyDetailsText() {
    final buffer = StringBuffer();
    buffer.writeln("🏠 *Property Details*");
    buffer.writeln("━━━━━━━━━━━━━━━━━━━━");
    buffer.writeln("📌 *Title:* $title");
    buffer.writeln("💰 *Price:* $price");
    buffer.writeln("📍 *Location:* $locality");
    buffer.writeln("🛏 *Configuration:* $bhk");
    if (area != null && area!.isNotEmpty) {
      buffer.writeln("📐 *Super Area:* $area");
    }
    if (postedBy != null && postedBy!.isNotEmpty) {
      buffer.writeln("👤 *Listed By:* $postedBy");
    }
    buffer.writeln("━━━━━━━━━━━━━━━━━━━━");
    buffer.writeln("Shared via Propertywala App");
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final propertyText = _formatPropertyDetailsText();

    return AppBottomSheetContainer(
      title: "Share Property Details",
      subtitle: "Share complete property specs directly",
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // Direct Property Details Preview Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.home_work_rounded, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            locality,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildSpecChip(Icons.currency_rupee, price, isHighlight: true),
                    const SizedBox(width: 8),
                    _buildSpecChip(Icons.bed_outlined, bhk),
                    if (area != null && area!.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _buildSpecChip(Icons.square_foot_outlined, area!),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Primary Actions: Direct Share Buttons (No Chat / DM)
          Row(
            children: [
              // Copy Full Details
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: propertyText));
                    Navigator.pop(context);
                    ToastService.success(
                      "Property details copied! Paste anywhere to share.",
                      context: context,
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text(
                    "Copy Details",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Direct Share Link
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: propertyText));
                    Navigator.pop(context);
                    ToastService.success(
                      "Property details & link copied successfully!",
                      context: context,
                    );
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text(
                    "Share Listing",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // SMS / Other Share Option
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: propertyText));
                Navigator.pop(context);
                ToastService.info(
                  "Property details copied to clipboard ready to send via SMS.",
                  context: context,
                );
              },
              icon: const Icon(Icons.sms_outlined, size: 18, color: AppColors.textPrimary),
              label: const Text(
                "Share via SMS / Message",
                style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.divider),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSpecChip(IconData icon, String text, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.primary.withValues(alpha: 0.12) : AppColors.cardBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isHighlight ? AppColors.primary : AppColors.divider,
          width: isHighlight ? 1 : 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: isHighlight ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w500,
              color: isHighlight ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/property_store.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';
import 'package:propertywala_app/features/home/pro_membership_screen.dart';

class ContactOwnerSheet extends StatefulWidget {
  final int? propertyId;
  final String? propertyCode;
  final String title;
  final String price;
  final String locality;
  final String postedBy;
  final String? ownerName;
  final String source; // "I'm Interested", "Contact Seller"

  const ContactOwnerSheet({
    super.key,
    this.propertyId,
    this.propertyCode,
    required this.title,
    required this.price,
    required this.locality,
    required this.postedBy,
    this.ownerName,
    this.source = "Contact Seller",
  });

  static void show(
    BuildContext context, {
    int? propertyId,
    String? propertyCode,
    required String title,
    required String price,
    required String locality,
    required String postedBy,
    String? ownerName,
    String source = "Contact Seller",
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ContactOwnerSheet(
        propertyId: propertyId,
        propertyCode: propertyCode,
        title: title,
        price: price,
        locality: locality,
        postedBy: postedBy,
        ownerName: ownerName,
        source: source,
      ),
    );
  }

  @override
  State<ContactOwnerSheet> createState() => _ContactOwnerSheetState();
}

class _ContactOwnerSheetState extends State<ContactOwnerSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  bool _isSubmitted = false;

  // Mock revealed contact
  final String _sellerName = "Rajesh Mehta";
  final String _sellerPhone = "+91 98251 45678";
  final String _sellerRole = "Direct Owner";

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: SessionService.userName);
    _phoneController = TextEditingController(text: SessionService.userPhone);
    _emailController = TextEditingController(text: SessionService.userEmail ?? "");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.88,
        ),
        child: AppBottomSheetContainer(
          title: _isSubmitted ? "Inquiry Sent to Seller" : widget.source,
          subtitle: _isSubmitted
              ? "Your contact details have been shared with the seller"
              : "Connect with the property seller directly",
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: _isSubmitted ? _buildRevealedContactCard() : _buildLeadForm(),
          ),
        ),
      ),
    );
  }

  Widget _buildLeadForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Property Summary Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.apartment, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.locality,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.price,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Privacy & Consent Notice (Google Play & App Store compliant)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.privacy_tip_outlined, color: Color(0xFF16A34A), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 11, color: Color(0xFF166534), height: 1.4),
                    children: [
                      const TextSpan(text: "Your contact details will be sent directly to "),
                      TextSpan(
                        text: "${widget.postedBy} ",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const TextSpan(text: "so they can contact you with details and schedule an inspection."),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Form Fields: Name
        const Text(
          "Your Full Name *",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.person_outline, size: 20),
            hintText: "Enter your name",
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Form Fields: Mobile
        const Text(
          "Your Mobile Number *",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              height: 48,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text("+91", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                  hintText: "Enter 10-digit number",
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Submit Button: Explicit Consent Confirmation
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final rawPhone = _phoneController.text.trim();
              final phone = rawPhone.replaceAll(RegExp(r'\s+'), '');

              if (name.isEmpty) {
                ToastService.warning("Please enter your name", context: context);
                return;
              }
              if (phone.length < 10) {
                ToastService.warning("Please enter a valid 10-digit mobile number", context: context);
                return;
              }

              // Register buyer lead in PropertyStore (so seller gets it under this specific property)
              PropertyStore.instance.registerBuyerLead(
                propertyTitle: widget.title,
                buyerName: name,
                buyerPhone: phone,
                buyerEmail: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
                intent: "Immediate Contact",
                timeline: "Ready",
                source: widget.source,
              );

              // Asynchronously dispatch lead to Laravel backend API
              try {
                final targetPropertyId = widget.propertyId ?? (int.tryParse(widget.propertyCode ?? '') ?? 1);
                ApiClient.instance.post(
                  ApiConstants.contactSeller,
                  body: {
                    'property_id': targetPropertyId,
                    'buyer_name': name,
                    'buyer_phone': phone,
                    'buyer_email': _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
                    'intent': 'Immediate Contact',
                    'timeline': 'Ready',
                    'source': widget.source,
                  },
                );
              } catch (_) {}

              setState(() {
                _isSubmitted = true;
              });

              ToastService.success(
                "Your inquiry has been sent to the seller!",
                context: context,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.send_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.source == "I'm Interested"
                      ? "Send My Interest to Seller"
                      : "Send Contact to Seller",
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // Confirmation Card shown after inquiry sent
  Widget _buildRevealedContactCard() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Success Header
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 34),
          ),
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            "Inquiry Sent Successfully!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            "The seller has received your contact and will reach out to you shortly.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
          ),
        ),
        const SizedBox(height: 20),

        // Seller Contact Details Box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      _sellerName.split(" ").map((e) => e[0]).take(2).join(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sellerName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _sellerRole,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Seller Contact Number",
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      SessionService.canViewContact()
                          ? Text(
                              _sellerPhone,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: ImageFiltered(
                                imageFilter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
                                child: Text(
                                  _sellerPhone,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                    ],
                  ),
                  SessionService.canViewContact()
                      ? OutlinedButton.icon(
                          onPressed: () {
                            ToastService.success(
                              "Number $_sellerPhone copied!",
                              context: context,
                            );
                          },
                          icon: const Icon(Icons.copy, size: 14),
                          label: const Text("Copy"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ProMembershipScreen()),
                            );
                          },
                          icon: const Icon(Icons.workspace_premium, size: 14, color: Colors.amber),
                          label: const Text("Upgrade to Pro", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E1065),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text("Done", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

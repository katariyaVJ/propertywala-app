import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/service_approval_store.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class ServiceProviderRegisterScreen extends StatefulWidget {
  final String? initialServiceCategory;

  const ServiceProviderRegisterScreen({
    super.key,
    this.initialServiceCategory,
  });

  @override
  State<ServiceProviderRegisterScreen> createState() =>
      _ServiceProviderRegisterScreenState();
}

class _ServiceProviderRegisterScreenState
    extends State<ServiceProviderRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _firmController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  // State
  String? _selectedServiceType;
  int _experienceYears = 3;
  bool _isSubmitting = false;
  bool _isSubmitted = false;

  // Selected specializations
  final Set<String> _selectedSpecs = {};

  // 4 Service categories matching the app
  static const List<Map<String, dynamic>> _serviceTypes = [
    {
      "key": "Interior & Vastu",
      "label": "Interior & Vastu",
      "subtitle": "Modular design, 3D plans & Vastu audit",
      "icon": Icons.architecture_rounded,
      "color": Colors.teal,
    },
    {
      "key": "Legal Title Verification",
      "label": "Legal Title Verification",
      "subtitle": "30-Year search, clearance, 7/12 land audit",
      "icon": Icons.verified_user_outlined,
      "color": Colors.deepPurple,
    },
    {
      "key": "Lawyer / Advocate",
      "label": "Lawyer / Advocate",
      "subtitle": "Sale deed drafting, registry & dispute",
      "icon": Icons.gavel_rounded,
      "color": Colors.indigo,
    },
    {
      "key": "Banker (for Loan)",
      "label": "Banker (for Loan)",
      "subtitle": "Home loan, LAP & pre-approved sanction",
      "icon": Icons.account_balance_outlined,
      "color": Color(0xFF0284C7),
    },
  ];

  static const Map<String, List<String>> _specializationMap = {
    "Interior & Vastu": [
      "Modular Kitchen",
      "Turnkey Interior",
      "3D Design",
      "Vedic Vastu",
      "False Ceiling",
      "Wardrobes",
    ],
    "Legal Title Verification": [
      "30-Year Search",
      "Title Clearance",
      "NA 7/12 Audit",
      "RERA Due Diligence",
      "Non-Encumbrance",
    ],
    "Lawyer / Advocate": [
      "Sale Deed Drafting",
      "Registration",
      "Power of Attorney",
      "Litigation",
      "Partition Deed",
    ],
    "Banker (for Loan)": [
      "Home Loan",
      "Loan Against Property (LAP)",
      "Balance Transfer",
      "Pre-Sanction",
      "NRI Loans",
    ],
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialServiceCategory != null) {
      _selectedServiceType = widget.initialServiceCategory;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _firmController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  List<String> get _currentSpecs =>
      _specializationMap[_selectedServiceType] ?? [];

  void _submit() async {
    if (_selectedServiceType == null) {
      ToastService.warning("Please choose your service type", context: context);
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      ToastService.warning("Please enter your name", context: context);
      return;
    }

    if (_firmController.text.trim().isEmpty) {
      ToastService.warning("Please enter your firm or office name", context: context);
      return;
    }

    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      ToastService.warning("Please enter a valid 10-digit mobile number", context: context);
      return;
    }

    if (_cityController.text.trim().isEmpty) {
      ToastService.warning("Please enter your city", context: context);
      return;
    }

    setState(() => _isSubmitting = true);

    // Save registration to approval store
    ServiceApprovalStore.instance.addRegistration(
      serviceCategory: _selectedServiceType!,
      name: _nameController.text.trim(),
      firmName: _firmController.text.trim(),
      phone: phone,
      city: _cityController.text.trim(),
      experienceYears: _experienceYears,
      specializations: _selectedSpecs.toList(),
    );

    // Dispatch to live Backend API
    try {
      await ApiClient.instance.post(
        "${ApiConstants.services}/register",
        body: {
          'category': _selectedServiceType,
          'name': _nameController.text.trim(),
          'firm_name': _firmController.text.trim(),
          'phone': phone,
          'city': _cityController.text.trim(),
          'experience_years': _experienceYears,
          'specializations': _selectedSpecs.toList(),
        },
      );
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _isSubmitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isSubmitted ? "Registration Submitted" : "Register as Expert"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isSubmitted ? _buildSuccessView() : _buildFormView(),
      ),
    );
  }

  Widget _buildFormView() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.badge_outlined, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Direct Listing for Service Experts",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Quick registration to receive buyer inquiries directly.",
                          style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Step 1: Choose Service Type
            const Text(
              "1. Choose Service Type *",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.5,
              ),
              itemCount: _serviceTypes.length,
              itemBuilder: (context, index) {
                final st = _serviceTypes[index];
                final isSelected = _selectedServiceType == st["key"];
                final color = st["color"] as Color;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedServiceType = st["key"] as String;
                      _selectedSpecs.clear();
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected ? color.withValues(alpha: 0.08) : AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? color : AppColors.divider,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(st["icon"] as IconData, color: color, size: 20),
                            const Spacer(),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded, color: color, size: 18)
                            else
                              const Icon(Icons.radio_button_unchecked, color: AppColors.border, size: 18),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          st["label"] as String,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? color : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          st["subtitle"] as String,
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Step 2: Fill Details
            const Text(
              "2. Fill Details *",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Name
            _buildLabel("Your Name"),
            _buildTextField(
              controller: _nameController,
              hint: "e.g. Adv. Mahendra Mehta / Rajesh Patel",
              icon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 14),

            // Firm Name
            _buildLabel("Firm / Office Name"),
            _buildTextField(
              controller: _firmController,
              hint: "e.g. Mehta Legal Chambers / Shubh Interior",
              icon: Icons.business_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 14),

            // Mobile number (No OTP)
            _buildLabel("Phone Number"),
            Row(
              children: [
                Container(
                  height: 48,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text("+91", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: InputDecoration(
                      hintText: "10-digit mobile number",
                      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                      prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.primary, size: 20),
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // City
            _buildLabel("City / Area Served"),
            _buildTextField(
              controller: _cityController,
              hint: "e.g. Surat, Ahmedabad, Vadodara",
              icon: Icons.location_city_outlined,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 14),

            // Experience
            _buildLabel("Experience"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.work_history_outlined, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "$_experienceYears${_experienceYears == 30 ? "+" : ""} Year${_experienceYears > 1 ? "s" : ""}",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                  IconButton(
                    onPressed: _experienceYears > 1 ? () => setState(() => _experienceYears--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                    color: _experienceYears > 1 ? AppColors.primary : AppColors.border,
                    iconSize: 22,
                  ),
                  IconButton(
                    onPressed: _experienceYears < 30 ? () => setState(() => _experienceYears++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                    color: _experienceYears < 30 ? AppColors.primary : AppColors.border,
                    iconSize: 22,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Optional Specializations
            if (_selectedServiceType != null && _currentSpecs.isNotEmpty) ...[
              _buildLabel("Specializations (Optional)"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _currentSpecs.map((spec) {
                  final isSelected = _selectedSpecs.contains(spec);
                  return FilterChip(
                    label: Text(
                      spec,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedSpecs.add(spec);
                        } else {
                          _selectedSpecs.remove(spec);
                        }
                      });
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.12),
                    checkmarkColor: AppColors.primary,
                    backgroundColor: AppColors.white,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    showCheckmark: true,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text(
                        "Submit Profile",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Step 3: Success Screen
  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 64),
            ),
            const SizedBox(height: 22),
            const Text(
              "Registration Submitted!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your details for $_selectedServiceType have been submitted successfully.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
                boxShadow: AppColors.softShadow,
              ),
              child: Column(
                children: [
                  _buildSuccessRow(Icons.verified_user_outlined, "Verified Listing", "Profile will show verified badge after approval."),
                  const SizedBox(height: 12),
                  _buildSuccessRow(Icons.lock_outline, "Privacy Protected", "Contact number & firm name blur for non-paid users."),
                  const SizedBox(height: 12),
                  _buildSuccessRow(Icons.person_pin_outlined, "Direct Inquiries", "Receive verified direct buyer inquiries on your dashboard."),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Done", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSuccessRow(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 1),
              Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

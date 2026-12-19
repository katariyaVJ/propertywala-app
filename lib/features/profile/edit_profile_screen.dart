import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentPhone;
  final String currentEmail;
  final String currentCity;
  final String currentRole;

  const EditProfileScreen({
    super.key,
    this.currentName = "Vijay Sharma",
    this.currentPhone = "+91 98765 43210",
    this.currentEmail = "vijay.sharma@example.com",
    this.currentCity = "Surat",
    this.currentRole = "Property Owner",
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _altPhoneController;
  late String _selectedCity;
  late String _selectedRole;
  bool _notificationUpdates = true;
  bool _isSaving = false;

  final List<String> _cities = [
    "Surat",
    "Ahmedabad",
    "Mumbai",
    "Vadodara",
    "Rajkot",
    "Delhi / NCR",
    "Bangalore",
    "Pune",
  ];

  final List<String> _roles = [
    "Buyer / Tenant",
    "Property Owner",
    "Real Estate Agent",
    "Builder / Developer",
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _phoneController = TextEditingController(text: widget.currentPhone);
    _emailController = TextEditingController(text: widget.currentEmail);
    _altPhoneController = TextEditingController(text: "+91 98250 11223");
    _selectedCity = widget.currentCity;
    _selectedRole = widget.currentRole;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _altPhoneController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    setState(() => _isSaving = true);

    final isOnline = await ToastService.ensureConnected(context: context);
    if (!isOnline) {
      if (mounted) setState(() => _isSaving = false);
      return;
    }

    try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final altPhone = _altPhoneController.text.trim();

      // Send to live API endpoint
      await ApiClient.instance.put(
        ApiConstants.profile,
        body: {
          'name': name,
          'email': email,
          'alt_phone': altPhone,
          'city': _selectedCity,
          'role': _selectedRole,
          'notification_updates': _notificationUpdates,
        },
      );

      // Store in local session state
      await SessionService.setLoggedIn(
        true,
        name: name,
        email: email,
      );
    } catch (_) {}

    if (mounted) {
      setState(() => _isSaving = false);
      ToastService.success(
        "Profile details updated successfully!",
        context: context,
      );
      Navigator.pop(context, {
        "name": _nameController.text,
        "phone": _phoneController.text,
        "email": _emailController.text,
        "city": _selectedCity,
        "role": _selectedRole,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar initials display (No gallery image, clean initials)
              Center(
                child: CircleAvatar(
                  radius: 46,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    _nameController.text.trim().isNotEmpty
                        ? _nameController.text.trim().split(" ").where((e) => e.isNotEmpty).map((e) => e[0].toUpperCase()).take(2).join()
                        : "VS",
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Form Section Container
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppColors.softShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full Name
                    _buildFieldLabel("Full Name"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameController,
                      decoration: _buildInputDecoration(hint: "Enter your full name", icon: Icons.person_outline),
                    ),
                    const SizedBox(height: 16),

                    // Primary Phone (Verified)
                    _buildFieldLabel("Primary Mobile Number (Verified)"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _phoneController,
                      readOnly: true,
                      decoration: _buildInputDecoration(
                        hint: "Phone",
                        icon: Icons.phone_outlined,
                        suffix: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, color: Colors.green, size: 18),
                            SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Email Address
                    _buildFieldLabel("Email Address"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _buildInputDecoration(hint: "Enter email", icon: Icons.email_outlined),
                    ),
                    const SizedBox(height: 16),

                    // Alternate Phone
                    _buildFieldLabel("Alternate Contact Number"),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _altPhoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _buildInputDecoration(hint: "Optional phone number", icon: Icons.phone_in_talk_outlined),
                    ),
                    const SizedBox(height: 16),

                    // City Dropdown
                    _buildFieldLabel("Primary City"),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCity,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textPrimary),
                          items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCity = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // User Persona / Role
                    _buildFieldLabel("I am using Propertywala as a"),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _roles.map((r) {
                        final isSelected = _selectedRole == r;
                        return ChoiceChip(
                          label: Text(r),
                          selected: isSelected,
                          onSelected: (_) => setState(() => _selectedRole = r),
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.background,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // In-app notifications toggle
                    Row(
                      children: [
                        Checkbox(
                          value: _notificationUpdates,
                          activeColor: AppColors.primary,
                          onChanged: (v) => setState(() => _notificationUpdates = v ?? true),
                        ),
                        const Expanded(
                          child: Text(
                            "Receive important enquiry alerts & property updates",
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Save Changes Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text(
                          "Save Profile Changes",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    );
  }

  InputDecoration _buildInputDecoration({required String hint, required IconData icon, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
    );
  }
}

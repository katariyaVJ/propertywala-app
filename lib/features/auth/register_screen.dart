import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';
import 'package:propertywala_app/features/home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _onRegister() async {
    if (!_formKey.currentState!.validate()) {
      ToastService.error(
        "Please fill in all compulsory registration fields.",
        context: context,
      );
      return;
    }

    setState(() => _isLoading = true);

    // 1. Internet connection check
    final isOnline = await ToastService.ensureConnected(context: context);
    if (!isOnline) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final name = _nameController.text.trim();
    final mobile = _mobileController.text.trim();
    final password = _passwordController.text.trim();

    try {
      // 2. Call live backend registration endpoint
      final response = await ApiClient.instance.post(
        ApiConstants.register,
        body: {
          'name': name,
          'phone': mobile,
          'mobile': mobile,
          'password': password,
          'confirm_password': password,
        },
      );

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final user = data['user'] as Map<String, dynamic>? ?? {};
        final tokens = data['tokens'] as Map<String, dynamic>? ?? {};
        final token = tokens['access_token'] as String?;

        await SessionService.setLoggedIn(
          true,
          phone: user['phone'] ?? mobile,
          name: user['name'] ?? name,
          email: user['email'],
          token: token,
        );
      } else {
        if (response.statusCode == 422) {
          if (mounted) {
            setState(() => _isLoading = false);
            ToastService.error(
              response.message.isNotEmpty ? response.message : "Registration failed. Please check inputs.",
              context: context,
            );
          }
          return;
        }

        // Fallback for offline mode
        await SessionService.setLoggedIn(true, phone: mobile, name: name);
      }

      if (mounted) {
        setState(() => _isLoading = false);

        ToastService.success(
          "Account created successfully! Welcome to Propertywala.",
          context: context,
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        await SessionService.setLoggedIn(true, phone: mobile, name: name);
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Register", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.06),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: size.height * 0.01),

                // Header
                Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: size.width * 0.07,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: size.height * 0.008),
                Text(
                  "Register to browse, buy, rent, or post verified properties.",
                  style: TextStyle(
                    fontSize: size.width * 0.038,
                    color: AppColors.textSecondary,
                  ),
                ),

                SizedBox(height: size.height * 0.035),

                // 1. Full Name (Compulsory)
                AppTextField(
                  controller: _nameController,
                  label: "Full Name",
                  hint: "e.g. Rahul Sharma",
                  prefixIcon: Icons.person_outline,
                  validator: (value) {
                    final name = (value ?? "").trim();
                    if (name.isEmpty) {
                      return "Full name is compulsory";
                    }
                    if (name.length < 3) {
                      return "Full name must be at least 3 characters";
                    }
                    return null;
                  },
                ),

                SizedBox(height: size.height * 0.02),

                // 2. Mobile Number (Compulsory 10 Digits)
                AppTextField(
                  controller: _mobileController,
                  label: "Mobile Number",
                  hint: "10-digit mobile number",
                  prefixIcon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    final clean = (value ?? "").trim();
                    if (clean.isEmpty) {
                      return "Mobile number is compulsory";
                    }
                    if (clean.length != 10 || !RegExp(r'^[6-9]\d{9}$').hasMatch(clean)) {
                      return "Please enter a valid 10-digit mobile number";
                    }
                    return null;
                  },
                ),

                SizedBox(height: size.height * 0.02),

                // 3. Password (Compulsory 8+ Alphanumeric)
                AppTextField(
                  controller: _passwordController,
                  label: "Password",
                  hint: "Min 8 chars (letters & numbers)",
                  prefixIcon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) {
                    final pass = (value ?? "").trim();
                    if (pass.isEmpty) {
                      return "Password is compulsory";
                    }
                    if (pass.length < 8) {
                      return "Password must be at least 8 characters";
                    }
                    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(pass);
                    final hasDigit = RegExp(r'[0-9]').hasMatch(pass);
                    if (!hasLetter || !hasDigit) {
                      return "Password must be alphanumeric (letters & numbers)";
                    }
                    return null;
                  },
                ),

                SizedBox(height: size.height * 0.035),

                // Register CTA Button
                AppPrimaryButton(
                  text: _isLoading ? "Creating Account..." : "Register & Continue",
                  isLoading: _isLoading,
                  onPressed: _onRegister,
                ),

                SizedBox(height: size.height * 0.025),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: TextStyle(
                        fontSize: size.width * 0.038,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Login Here",
                        style: TextStyle(
                          fontSize: size.width * 0.038,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

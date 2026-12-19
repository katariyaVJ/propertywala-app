import 'dart:math';
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/session_service.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/features/home/pro_membership_screen.dart';

class HomeLoanScreen extends StatefulWidget {
  const HomeLoanScreen({super.key});

  @override
  State<HomeLoanScreen> createState() => _HomeLoanScreenState();
}

class _HomeLoanScreenState extends State<HomeLoanScreen> {
  // Input Controllers for user to manually enter and calculate
  late final TextEditingController _amountController;
  late final TextEditingController _rateController;
  late final TextEditingController _tenureController;

  double _loanAmountLakhs = 45; // in Lakhs
  double _interestRate = 8.5; // percentage
  double _tenureYears = 20; // years

  // User Pro state connected with SessionService
  bool get _isProUser => SessionService.canViewContact();

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: "45");
    _rateController = TextEditingController(text: "8.5");
    _tenureController = TextEditingController(text: "20");
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  // Calculate Monthly EMI: [P x R x (1+R)^N]/[(1+R)^N-1]
  double get _monthlyEmi {
    final principal = _loanAmountLakhs * 100000;
    final monthlyRate = (_interestRate / 12) / 100;
    final months = _tenureYears * 12;

    if (months <= 0) return 0;
    if (monthlyRate == 0) return principal / months;
    final emi = (principal * monthlyRate * pow(1 + monthlyRate, months)) /
        (pow(1 + monthlyRate, months) - 1);
    return emi;
  }

  double get _totalPayment => _monthlyEmi * (_tenureYears * 12);
  double get _totalInterest => _totalPayment - (_loanAmountLakhs * 100000);

  String _formatIndianCurrency(double amount) {
    if (amount >= 10000000) {
      return "₹ ${(amount / 10000000).toStringAsFixed(2)} Cr";
    } else if (amount >= 100000) {
      return "₹ ${(amount / 100000).toStringAsFixed(2)} Lakhs";
    }
    return "₹ ${amount.round().toString().replaceAllMapped(RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'), (m) => '${m[1]},')}";
  }

  void _onAmountChanged(String val) {
    final parsed = double.tryParse(val);
    if (parsed != null && parsed > 0) {
      setState(() => _loanAmountLakhs = parsed);
    }
  }

  void _onRateChanged(String val) {
    final parsed = double.tryParse(val);
    if (parsed != null && parsed > 0) {
      setState(() => _interestRate = parsed);
    }
  }

  void _onTenureChanged(String val) {
    final parsed = double.tryParse(val);
    if (parsed != null && parsed > 0) {
      setState(() => _tenureYears = parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Home Loan & EMI Calculator"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Result Display Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2E1065), Color(0xFF5B21B6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5B21B6).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      "Estimated Monthly EMI",
                      style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "₹ ${_monthlyEmi.round().toString().replaceAllMapped(RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))'), (m) => '${m[1]},')}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Text(
                      "per month",
                      style: TextStyle(color: Colors.white60, fontSize: 11),
                    ),
                    const Divider(height: 24, color: Colors.white24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem("Principal", "₹ ${_loanAmountLakhs.round()} Lakhs"),
                        Container(width: 1, height: 28, color: Colors.white24),
                        _buildSummaryItem("Total Interest", _formatIndianCurrency(_totalInterest)),
                        Container(width: 1, height: 28, color: Colors.white24),
                        _buildSummaryItem("Total Amount", _formatIndianCurrency(_totalPayment)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 2. Input Fields (Replaced Sliders with Clean Direct Input Fields)
              _buildInputField(
                controller: _amountController,
                title: "Loan Amount (in Lakhs)",
                hint: "Enter amount e.g. 45",
                suffixText: "Lakhs (₹)",
                icon: Icons.currency_rupee,
                onChanged: _onAmountChanged,
              ),

              const SizedBox(height: 14),

              _buildInputField(
                controller: _rateController,
                title: "Interest Rate (% per annum)",
                hint: "Enter interest e.g. 8.5",
                suffixText: "% p.a.",
                icon: Icons.percent,
                onChanged: _onRateChanged,
              ),

              const SizedBox(height: 14),

              _buildInputField(
                controller: _tenureController,
                title: "Loan Tenure (Years)",
                hint: "Enter years e.g. 20",
                suffixText: "Years",
                icon: Icons.calendar_month_outlined,
                onChanged: _onTenureChanged,
              ),

              const SizedBox(height: 24),

              // 3. Direct Loan Advisor Contact Card (Name & Number Blurred for Free Plan)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.account_balance_outlined, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Bank Loan Advisor Assistance",
                                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Pre-sanction & low interest loans from HDFC, SBI, ICICI, BOB",
                                style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.divider),
                    const SizedBox(height: 14),

                    // Advisor Name Row (Blurred for Free, Clean for Pro)
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        const Text(
                          "Advisor: ",
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                        Expanded(
                          child: _isProUser
                              ? const Text(
                                  "Rajesh Patel (Home Loan Specialist)",
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      ImageFiltered(
                                        imageFilter: ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
                                        child: const Text(
                                          "Rajesh Patel (Loan Specialist)",
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: AppColors.divider),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.lock_outline, size: 11, color: AppColors.textSecondary),
                                            SizedBox(width: 4),
                                            Text(
                                              "Paid Plan Only",
                                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Advisor Phone Row (Blurred for Free, Clean for Pro)
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        const Text(
                          "Mobile: ",
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                        ),
                        Expanded(
                          child: _isProUser
                              ? const Text(
                                  "+91 98980 12345",
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      ImageFiltered(
                                        imageFilter: ImageFilter.blur(sigmaX: 6.5, sigmaY: 6.5),
                                        child: const Text(
                                          "+91 98980 12345",
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.05),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: AppColors.divider),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.lock_outline, size: 11, color: AppColors.textSecondary),
                                            SizedBox(width: 4),
                                            Text(
                                              "Paid Plan Only",
                                              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Action Buttons (Upgrade to PRO if free user, or Request Contact if Pro)
                    SizedBox(
                      width: double.infinity,
                      child: _isProUser
                          ? ElevatedButton.icon(
                              onPressed: () {
                                ToastService.info("Loan inquiry submitted to advisor.", context: context);
                              },
                              icon: const Icon(Icons.touch_app_outlined, size: 16),
                              label: const Text("Request Callback", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            )
                          : ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ProMembershipScreen()),
                                );
                              },
                              icon: const Icon(Icons.workspace_premium, size: 16, color: Colors.amber),
                              label: const Text(
                                "Unlock Advisor Details with PRO",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E293B),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String title,
    required String hint,
    required String suffixText,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
              suffixText: suffixText,
              suffixStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.primary),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

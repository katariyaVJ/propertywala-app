import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';

class BankAuctionDetailsScreen extends StatefulWidget {
  final Map<String, String> auctionData;

  const BankAuctionDetailsScreen({
    super.key,
    required this.auctionData,
  });

  @override
  State<BankAuctionDetailsScreen> createState() => _BankAuctionDetailsScreenState();
}

class _BankAuctionDetailsScreenState extends State<BankAuctionDetailsScreen> {
  bool _isParticipating = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final item = widget.auctionData;
    final itemType = item["type"] ?? "Property";
    final isCar = itemType == "Car";
    final isBike = itemType == "Bike";
    final isVehicle = isCar || isBike || itemType == "Vehicle";

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isVehicle ? "Vehicle Auction Details" : "Auction Details & Notice"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(size.width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bank & Status Banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isVehicle
                              ? [const Color(0xFF0F172A), const Color(0xFF334155)]
                              : [const Color(0xFF854D0E), const Color(0xFFD97706)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isBike
                                  ? Icons.two_wheeler_rounded
                                  : isCar
                                      ? Icons.directions_car_filled_rounded
                                      : Icons.account_balance,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item["bank"] ?? "Authorised Bank",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isVehicle
                                      ? "Bank Seized / Repossessed Vehicle Auction"
                                      : "SARFAESI Act 2002 E-Auction Notice",
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isVehicle ? (isBike ? "BIKE" : "CAR") : "PROPERTY",
                              style: TextStyle(
                                color: isVehicle ? const Color(0xFF0F172A) : const Color(0xFF854D0E),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: size.height * 0.02),

                    // Title
                    Text(
                      item["title"] ?? "Bank Auction Listing",
                      style: TextStyle(
                        fontSize: size.width * 0.048,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item["locality"] ?? "Secured Stockyard / Bank Location",
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ),
                      ],
                    ),

                    // Dedicated Vehicle Specs Card (for Cars & Bikes)
                    if (isVehicle) ...[
                      SizedBox(height: size.height * 0.02),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.divider),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isBike ? Icons.two_wheeler_rounded : Icons.directions_car_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  isBike ? "Two-Wheeler Specs & Inspection" : "Vehicle Specs & Inspection",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18, color: AppColors.divider),
                            Builder(
                              builder: (context) {
                                final modelRaw = item["vehicleModel"] ?? "";
                                final parts = modelRaw.contains("•")
                                    ? modelRaw.split("•").map((s) => s.trim()).toList()
                                    : <String>[];
                                final yearDisplay = parts.isNotEmpty
                                    ? parts.first
                                    : (modelRaw.isNotEmpty ? modelRaw : "2022");
                                final kmDisplay = parts.length > 1 ? parts.last : "Inspection Verified";

                                return Wrap(
                                  spacing: 12,
                                  runSpacing: 10,
                                  children: [
                                    _buildVehicleBadge(Icons.calendar_today_outlined, "Year", yearDisplay),
                                    _buildVehicleBadge(Icons.speed_outlined, "Kilometers", kmDisplay),
                                    _buildVehicleBadge(Icons.local_gas_station_outlined, "Fuel / Drive", isBike ? "Petrol" : "Diesel / Petrol"),
                                    _buildVehicleBadge(Icons.description_outlined, "RC Book", "Bank Held (Original)"),
                                    _buildVehicleBadge(Icons.vpn_key_outlined, "Keys", "Available (Single / Dual)"),
                                    _buildVehicleBadge(Icons.shield_outlined, "Insurance", "Valid 3rd Party"),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: size.height * 0.02),

                    // Price & EMD Valuation Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Reserve Price (Start Bid)", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const SizedBox(height: 2),
                                    Text(
                                      item["reservePrice"] ?? "₹ 1.20 Lakhs",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: size.width * 0.05,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text("Est. Market Value", style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    const SizedBox(height: 2),
                                    Text(
                                      item["marketPrice"] ?? "₹ 2.00 Lakhs",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: size.width * 0.04,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.lineThrough,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: AppColors.divider),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildMetric(label: "Earnest Money (EMD)", value: item["emdAmount"] ?? "10%"),
                              _buildMetric(label: "Auction Date", value: item["auctionDate"] ?? "Upcoming"),
                              _buildMetric(label: "Bid Step", value: isBike ? "₹ 2,000" : isCar ? "₹ 10,000" : "₹ 50,000"),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: size.height * 0.025),

                    // Comprehensive In-App Statutory Legal Notice (Zero PDF Hassle)
                    SectionHeader(title: isVehicle ? "Statutory Seizure & Vehicle Details" : "Official SARFAESI Notice & Title Brief"),
                    SizedBox(height: size.height * 0.012),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(Icons.verified_user_outlined, color: AppColors.primary, size: 18),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                "Certified Legal & Title Particulars",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.textPrimary),
                              ),
                            ],
                          ),
                          const Divider(height: 20, color: AppColors.divider),

                          if (!isVehicle) ...[
                            _buildLegalRow("Statutory Authority", "Securitisation & SARFAESI Act, 2002"),
                            _buildLegalRow("Authorized Officer", "${item['bank']} Stressed Assets Management Wing"),
                            _buildLegalRow("Property Possession", "Physical & Symbolic Possession Taken"),
                            _buildLegalRow("Encumbrance Status", "Clean Title / Free from prior encumbrances"),
                            _buildLegalRow("Auction Portal", "Government MSTC / e-Bkray Certified Portal"),
                            _buildLegalRow("Tender EMD Account", "${item['bank']} SARFAESI Escrow Pool Account"),
                          ] else ...[
                            _buildLegalRow("Seizure Authority", "Secured Hypothecation Default Recovery"),
                            _buildLegalRow("RC Registration", "Original RC Smartcard with Authorized Nodal Officer"),
                            _buildLegalRow("Chassis & Engine", "Physically Verified & Matching RTO Records"),
                            _buildLegalRow("Bank NOC", "Immediate Form 35 Bank Clearance upon full payment"),
                            _buildLegalRow("Yard Stock Location", item["locality"] ?? "Secured Central Recovery Yard"),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: size.height * 0.02),

                    // Step-by-Step Bidding Guide (Zero Backend Load)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.checklist_rtl_rounded, color: Color(0xFF0F172A), size: 20),
                              SizedBox(width: 8),
                              Text(
                                "How to Participate (Simple 3 Steps)",
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildStepGuide(1, "Physical Inspection", "Visit the premises / yard to evaluate the condition."),
                          _buildStepGuide(2, "Submit EMD (Earnest Money)", "Deposit ${item['emdAmount']} via RTGS/NEFT to bank escrow before auction date."),
                          _buildStepGuide(3, "Live e-Bidding", "Participate on the certified portal on ${item['auctionDate']}. Highest bidder wins!"),
                        ],
                      ),
                    ),

                    SizedBox(height: size.height * 0.02),

                    // Important Notice Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline, color: Color(0xFFB45309), size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              isVehicle
                                  ? "Vehicles are sold on 'As Is Where Is' basis at bank stockyard. Test rides & mechanical inspection allowed with yard manager."
                                  : "Properties in bank auctions are sold on 'As Is Where Is' and 'Whatever There Is' basis. Physical inspection is permitted on prior appointment.",
                              style: const TextStyle(fontSize: 12, color: Color(0xFF78350F), height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Sticky Action Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: Text(isVehicle ? "Inspect Vehicle at Yard" : "Physical Inspection"),
                            content: Text(
                              isVehicle
                                  ? "Visit the authorized bank yard to inspect this ${item['title']}. Yard timings: 10 AM to 5 PM."
                                  : "Schedule accompanied inspection with bank nodal officer on Saturday 11:00 AM.",
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  ToastService.success(
                                    "Inspection requested! Nodal officer details sent via SMS.",
                                    context: context,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Confirm"),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.remove_red_eye_outlined, size: 16),
                      label: Text(isVehicle ? "Inspect at Yard" : "Inspect Property", style: const TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: size.width * 0.03),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _isParticipating = !_isParticipating);
                        if (_isParticipating) {
                          ToastService.success(
                            "Registered for e-Auction! Nodal desk has received your bid intent.",
                            context: context,
                          );
                        } else {
                          ToastService.info(
                            "Bid registration cancelled.",
                            context: context,
                          );
                        }
                      },
                      icon: Icon(_isParticipating ? Icons.check_circle : Icons.gavel, size: 16),
                      label: Text(
                        _isParticipating ? "Bid Registered" : "Participate in Bid",
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isParticipating ? Colors.green : AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleBadge(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
              Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildLegalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildStepGuide(int stepNum, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: AppColors.primary,
            child: Text("$stepNum", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 1),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

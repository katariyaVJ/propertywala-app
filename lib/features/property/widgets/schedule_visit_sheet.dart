import 'package:flutter/material.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/widgets/common_widgets.dart';

class ScheduleVisitSheet extends StatefulWidget {
  final String title;
  final String locality;
  final String price;

  const ScheduleVisitSheet({
    super.key,
    required this.title,
    required this.locality,
    required this.price,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String locality,
    required String price,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ScheduleVisitSheet(
        title: title,
        locality: locality,
        price: price,
      ),
    );
  }

  @override
  State<ScheduleVisitSheet> createState() => _ScheduleVisitSheetState();
}

class _ScheduleVisitSheetState extends State<ScheduleVisitSheet> {
  String _selectedDate = "Tomorrow"; // Today, Tomorrow, This Saturday, This Sunday
  String _selectedTimeSlot = "11:00 AM - 01:00 PM";
  int _visitorsCount = 2;
  bool _needCab = false;
  final _pickupController = TextEditingController(text: "Vesu, Surat");
  bool _isBooked = false;

  final List<String> _dateOptions = [
    "Today",
    "Tomorrow",
    "This Saturday",
    "This Sunday",
  ];

  final List<String> _timeSlots = [
    "10:00 AM - 12:00 PM",
    "11:00 AM - 01:00 PM",
    "02:00 PM - 04:00 PM",
    "04:30 PM - 06:30 PM",
  ];

  @override
  void dispose() {
    _pickupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: AppBottomSheetContainer(
        title: "Schedule Free Site Visit",
        subtitle: "Guided tour with assigned Propertywala executive",
        child: SingleChildScrollView(
          child: _isBooked ? _buildConfirmedPass() : _buildBookingForm(),
        ),
      ),
    );
  }

  Widget _buildBookingForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Property Preview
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
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.location_city, color: AppColors.primary, size: 24),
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
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.locality,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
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
        const SizedBox(height: 18),

        // 1. Select Date
        const Text(
          "1. Choose Visit Date",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _dateOptions.map((date) {
            final isSelected = _selectedDate == date;
            return ChoiceChip(
              label: Text(date),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedDate = date),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.textPrimary,
              ),
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),

        // 2. Select Time Slot
        const Text(
          "2. Choose Preferred Time Slot",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _timeSlots.map((slot) {
            final isSelected = _selectedTimeSlot == slot;
            return ChoiceChip(
              label: Text(slot),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedTimeSlot = slot),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              labelStyle: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.textPrimary,
              ),
              side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),

        // 3. Visitors Count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Number of Visitors",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _visitorsCount > 1 ? () => setState(() => _visitorsCount--) : null,
                  icon: const Icon(Icons.remove_circle_outline, size: 22),
                  color: AppColors.primary,
                ),
                Text(
                  "$_visitorsCount People",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                IconButton(
                  onPressed: _visitorsCount < 8 ? () => setState(() => _visitorsCount++) : null,
                  icon: const Icon(Icons.add_circle_outline, size: 22),
                  color: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4. Free Cab Pickup Switcher (99acres VIP benefit)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.local_taxi, color: AppColors.warning, size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Complimentary Cab Pickup",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Free AC ride to the site & back (Zero charges)",
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _needCab,
                    activeThumbColor: AppColors.warning,
                    onChanged: (val) => setState(() => _needCab = val),
                  ),
                ],
              ),
              if (_needCab) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _pickupController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.my_location, size: 18),
                    hintText: "Enter pickup address",
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Confirm Button
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () async {
              final isOnline = await ToastService.ensureConnected();
              if (!isOnline) return;
              if (!mounted) return;

              setState(() {
                _isBooked = true;
              });

              ToastService.success(
                "Site visit booked successfully! Pass generated.",
                context: context,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_available, size: 20),
                SizedBox(width: 8),
                Text(
                  "Confirm Free Site Visit",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // Visit Confirmed Pass Screen
  Widget _buildConfirmedPass() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: AppColors.success, size: 38),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          "Site Visit Confirmed! 🎉",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 4),
        const Text(
          "Booking ID: #PW-VISIT-8842",
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),

        // Visit Pass Details Container
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                widget.locality,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Date", style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      Text(_selectedDate, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Time Slot", style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      Text(_selectedTimeSlot, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Assigned Executive
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.person, color: Colors.white, size: 18),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Site Executive Assigned", style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                          Text("Amit Sharma (+91 98765 12340)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Added to My Activity Tag
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.history_toggle_off, color: AppColors.primary, size: 16),
              SizedBox(width: 8),
              Text(
                "Added to My Activity > Site Visits",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Done CTA
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Done"),
          ),
        ),
      ],
    );
  }
}

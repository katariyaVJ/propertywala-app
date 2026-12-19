import 'package:flutter/material.dart';
import 'package:propertywala_app/core/services/service_approval_store.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/empty_state_view.dart';
import 'package:propertywala_app/features/services/service_provider_register_screen.dart';

class MyServiceRequestsScreen extends StatefulWidget {
  const MyServiceRequestsScreen({super.key});

  @override
  State<MyServiceRequestsScreen> createState() => _MyServiceRequestsScreenState();
}

class _MyServiceRequestsScreenState extends State<MyServiceRequestsScreen> {
  @override
  void initState() {
    super.initState();
    ServiceApprovalStore.instance.syncFromBackend();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("My Service Registrations"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => ServiceApprovalStore.instance.syncFromBackend(),
          child: ValueListenableBuilder<List<RegisteredServiceItem>>(
            valueListenable: ServiceApprovalStore.instance.notifier,
            builder: (context, items, _) {
              if (items.isEmpty) {
                return Center(
                  child: EmptyStateView(
                    icon: Icons.assignment_outlined,
                    title: "No Service Registered Yet",
                    subtitle: "Register your professional service to receive verified inquiries directly in the app.",
                    buttonText: "Register Service",
                    onButtonPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ServiceProviderRegisterScreen(),
                        ),
                      );
                    },
                  ),
                );
              }

              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _buildServiceRegistrationCard(context, item);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildServiceRegistrationCard(BuildContext context, RegisteredServiceItem item) {
    final status = item.status.toLowerCase();
    final isApproved = status == "approved";
    final isRejected = status == "rejected";

    final Color statusColor = isApproved
        ? const Color(0xFF16A34A)
        : isRejected
            ? AppColors.error
            : const Color(0xFFD97706);

    final String statusLabel = isApproved
        ? "Approved"
        : isRejected
            ? "Rejected"
            : "Pending";

    final IconData statusIcon = isApproved
        ? Icons.check_circle_rounded
        : isRejected
            ? Icons.cancel_rounded
            : Icons.hourglass_top_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Service Category & Status Badge (Pending, Approved, Rejected)
          Row(
            children: [
              Expanded(
                child: Text(
                  item.serviceCategory,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 13),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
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

          // Exact Form Fields Submitted during registration:
          // 1. Full Name
          _buildInfoRow(Icons.person_outline, "Name", item.name),
          const SizedBox(height: 8),

          // 2. Firm / Business Name
          _buildInfoRow(Icons.business_outlined, "Firm", item.firmName),
          const SizedBox(height: 8),

          // 3. Mobile Number
          _buildInfoRow(Icons.phone_outlined, "Mobile", "+91 ${item.phone}"),
          const SizedBox(height: 8),

          // 4. Primary City
          _buildInfoRow(Icons.location_on_outlined, "City", item.city),
          const SizedBox(height: 8),

          // 5. Total Experience
          _buildInfoRow(Icons.work_history_outlined, "Experience", "${item.experienceYears} Years"),

          // 6. Selected Specializations (if any chosen during registration)
          if (item.specializations.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              "Specializations:",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.specializations.map((spec) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Text(
                    spec,
                    style: const TextStyle(fontSize: 11, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                  ),
                );
              }).toList(),
            ),
          ],

          // Rejection Reason (only shown if status is rejected)
          if (isRejected && item.rejectionReason != null && item.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.error, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Reason: ${item.rejectionReason}",
                      style: const TextStyle(fontSize: 11.5, color: AppColors.error, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          "$label: ",
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

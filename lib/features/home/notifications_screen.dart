import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/core/services/toast_service.dart';
import 'package:propertywala_app/core/theme/app_colors.dart';
import 'package:propertywala_app/core/widgets/empty_state_view.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedFilterIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLiveNotifications();
  }

  Future<void> _fetchLiveNotifications() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiClient.instance.get(ApiConstants.notifications);
      if (response.success && response.data != null) {
        final List<dynamic> list = (response.data is List)
            ? response.data as List<dynamic>
            : ((response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? []);

        if (list.isNotEmpty) {
          final List<Map<String, dynamic>> fetched = [];
          for (final item in list) {
            if (item is Map<String, dynamic>) {
              final cat = (item["category"] ?? "System").toString();
              IconData icon = Icons.notifications_outlined;
              Color iconColor = AppColors.primary;
              String type = "System";

              if (cat.contains("lead")) {
                icon = Icons.chat_bubble_outline;
                iconColor = AppColors.primaryLight;
                type = "Leads";
              } else if (cat.contains("price")) {
                icon = Icons.trending_down;
                iconColor = Colors.green;
                type = "Price Drop";
              } else if (cat.contains("pay") || cat.contains("pro")) {
                icon = Icons.receipt_long;
                iconColor = Colors.purple;
                type = "Payment";
              }

              fetched.add({
                "id": item["id"]?.toString() ?? "",
                "type": type,
                "title": item["title"] ?? "Notification",
                "message": item["message"] ?? "",
                "time": "Recent",
                "isUnread": !(item["is_read"] == true || item["is_read"] == 1),
                "icon": icon,
                "iconColor": iconColor,
              });
            }
          }
          if (mounted) {
            setState(() {
              _notifications.clear();
              _notifications.addAll(fetched);
              _isLoading = false;
            });
          }
        } else {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  final List<Map<String, dynamic>> _notifications = [
    {
      "id": "1",
      "type": "Price Drop",
      "title": "Price Dropped by ₹ 5 Lakhs! 📉",
      "message": "3 BHK in Godrej Woods, Noida has been reduced from ₹ 1.50 Cr to ₹ 1.45 Cr.",
      "time": "10 mins ago",
      "isUnread": true,
      "icon": Icons.trending_down,
      "iconColor": Colors.green,
    },
    {
      "id": "2",
      "type": "Leads",
      "title": "New Buyer Inquiry Received 💬",
      "message": "Rajiv Patel is interested in your 2 BHK Flat in Andheri West and requested a site visit.",
      "time": "1 hour ago",
      "isUnread": true,
      "icon": Icons.chat_bubble_outline,
      "iconColor": AppColors.primaryLight,
    },
    {
      "id": "3",
      "type": "Payment",
      "title": "Rent Payment Successful & HRA Ready 💳",
      "message": "₹ 28,000 paid to Rameshwar Realty. Your stamped HRA rent receipt is ready for download.",
      "time": "Yesterday",
      "isUnread": false,
      "icon": Icons.receipt_long,
      "iconColor": Colors.purple,
    },
    {
      "id": "4",
      "type": "System",
      "title": "KYC Document Verification Approved ✅",
      "message": "Your profile has been upgraded to 'Verified Seller' with the official blue badge.",
      "time": "2 days ago",
      "isUnread": false,
      "icon": Icons.verified,
      "iconColor": Colors.blue,
    },
    {
      "id": "5",
      "type": "Price Drop",
      "title": "High Yield Rental Alert in Vesu 🏢",
      "message": "A premium 2 BHK flat matching your saved search in Vesu, Surat is listed at ₹ 22,000/mo.",
      "time": "3 days ago",
      "isUnread": false,
      "icon": Icons.notifications_active_outlined,
      "iconColor": Colors.amber,
    },
  ];

  int get _unreadCount => _notifications.where((n) => n["isUnread"] == true).length;

  void _markAllAsRead() async {
    setState(() {
      for (var n in _notifications) {
        n["isUnread"] = false;
      }
    });
    ApiClient.instance.patch(ApiConstants.markNotificationsRead);
    ToastService.success("All notifications marked as read", context: context);
  }

  void _clearAllNotifications() async {
    setState(() {
      _notifications.clear();
    });
    ApiClient.instance.delete(ApiConstants.clearNotifications);
    ToastService.info("Cleared all notifications", context: context);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final filterCategories = ["All", "Price Drops", "Leads", "Payments", "System"];

    final filteredList = _selectedFilterIndex == 0
        ? _notifications
        : _notifications.where((n) {
            if (_selectedFilterIndex == 1) return n["type"] == "Price Drop";
            if (_selectedFilterIndex == 2) return n["type"] == "Leads";
            if (_selectedFilterIndex == 3) return n["type"] == "Payment";
            return n["type"] == "System";
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Notifications & Alerts"),
        centerTitle: true,
        actions: [
          if (_notifications.isNotEmpty) ...[
            if (_unreadCount > 0)
              TextButton(
                onPressed: _markAllAsRead,
                child: const Text(
                  "Mark All Read",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined, color: AppColors.textSecondary),
              tooltip: "Clear All",
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text("Clear Notifications?"),
                    content: const Text("Are you sure you want to clear all notifications from your feed?"),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _clearAllNotifications();
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                        child: const Text("Clear All"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Categories Bar
            Container(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.04, vertical: size.height * 0.012),
              color: AppColors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(filterCategories.length, (index) {
                    final isSelected = _selectedFilterIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filterCategories[index]),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.background,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.divider),
                        onSelected: (val) => setState(() => _selectedFilterIndex = index),
                      ),
                    );
                  }),
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),

            // Notifications Feed
            Expanded(
              child: filteredList.isEmpty
                  ? EmptyStateView(
                      icon: Icons.notifications_off_outlined,
                      title: "No Notifications Here",
                      subtitle: _selectedFilterIndex == 0
                          ? "You're all caught up! New inquiries, price drops, and alerts will appear here."
                          : "No notifications found under '${filterCategories[_selectedFilterIndex]}'.",
                      buttonText: _selectedFilterIndex != 0 ? "View All Notifications" : null,
                      onButtonPressed: _selectedFilterIndex != 0
                          ? () => setState(() => _selectedFilterIndex = 0)
                          : null,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _fetchLiveNotifications,
                      child: ListView.builder(
                        padding: EdgeInsets.all(size.width * 0.04),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                        final notif = filteredList[index];
                        final isUnread = notif["isUnread"] as bool;

                        return Dismissible(
                          key: Key(notif["id"] as String),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            setState(() {
                              _notifications.removeWhere((item) => item["id"] == notif["id"]);
                            });
                            ToastService.info("Notification removed", context: context);
                          },
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                notif["isUnread"] = false;
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isUnread
                                    ? const Color(0xFF3B1E7B).withValues(alpha: 0.04)
                                    : AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isUnread
                                      ? const Color(0xFF3B1E7B).withValues(alpha: 0.3)
                                      : AppColors.divider,
                                ),
                                boxShadow: AppColors.softShadow,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (notif["iconColor"] as Color).withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(notif["icon"] as IconData, color: notif["iconColor"] as Color, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                notif["title"] as String,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            if (isUnread)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          notif["message"] as String,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          notif["time"] as String,
                                          style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

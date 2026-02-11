import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/constants.dart';

class Helpers {
  static String formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String formatDateTime(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM d, yyyy • h:mm a').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  static String timeAgo(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(date);

      if (diff.inDays > 30) return DateFormat('MMM d').format(date);
      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
      return 'Just now';
    } catch (e) {
      return '';
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
      case 'pending':
        return AppColors.info;
      case 'scheduled':
        return AppColors.primaryLight;
      case 'departed':
      case 'in_transit':
        return AppColors.warning;
      case 'arrived':
      case 'out_for_delivery':
      case 'picked_up':
        return AppColors.primaryDark;
      case 'completed':
      case 'delivered':
      case 'paid':
        return AppColors.success;
      case 'cancelled':
      case 'failed':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  static IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'upcoming':
        return Icons.schedule_rounded;
      case 'pending':
        return Icons.hourglass_top_rounded;
      case 'scheduled':
        return Icons.event_rounded;
      case 'departed':
        return Icons.flight_takeoff_rounded;
      case 'in_transit':
        return Icons.local_shipping_rounded;
      case 'arrived':
        return Icons.location_on_rounded;
      case 'out_for_delivery':
        return Icons.delivery_dining_rounded;
      case 'delivered':
        return Icons.check_circle_rounded;
      case 'picked_up':
        return Icons.inventory_2_rounded;
      case 'completed':
        return Icons.task_alt_rounded;
      case 'cancelled':
        return Icons.cancel_rounded;
      case 'failed':
        return Icons.error_rounded;
      case 'paid':
        return Icons.payments_rounded;
      case 'unpaid':
        return Icons.money_off_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  static IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'documents':
        return Icons.description_rounded;
      case 'clothing':
        return Icons.checkroom_rounded;
      case 'electronics':
        return Icons.devices_rounded;
      case 'food':
        return Icons.restaurant_rounded;
      case 'furniture':
        return Icons.chair_rounded;
      case 'appliance':
        return Icons.kitchen_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  static IconData getTripUpdateIcon(String type) {
    switch (type.toLowerCase()) {
      case 'departure':
        return Icons.sailing_rounded;
      case 'in_transit':
        return Icons.directions_boat_rounded;
      case 'delay':
        return Icons.warning_rounded;
      case 'arrival':
        return Icons.location_on_rounded;
      case 'weather':
        return Icons.cloud_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  static String formatCurrency(dynamic amount) {
    if (amount == null) return '₱0.00';
    final num value = amount is String ? double.tryParse(amount) ?? 0 : amount;
    return '₱${NumberFormat('#,##0.00').format(value)}';
  }

  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}

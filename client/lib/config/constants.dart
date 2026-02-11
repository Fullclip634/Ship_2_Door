import 'package:flutter/material.dart';

class AppColors {
  // Primary palette from Ship2Door logo
  static const Color primary = Color(0xFFF5901B);       // Orange
  static const Color primaryLight = Color(0xFFFFA94D);
  static const Color primaryDark = Color(0xFFD97706);
  
  static const Color secondary = Color(0xFF1B3A5C);     // Navy Blue
  static const Color secondaryLight = Color(0xFF2D5A8E);
  static const Color secondaryDark = Color(0xFF0F2439);
  
  // Backgrounds
  static const Color background = Color(0xFFF8FAFB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);
  
  // Text
  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);
  
  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);
  
  // Borders & dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF3F4F6);
  
  // Shadows
  static const Color shadow = Color(0x1A000000);
  
  // Shimmer
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF1F5F9);
}

class AppConstants {
  static const String appName = 'Ship2Door';
  static const String appTagline = 'Manila ↔ Bohol Cargo Delivery';
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android emulator
  static const String webBaseUrl = 'http://localhost:5000/api'; // Web/Desktop
  
  // Booking status labels
  static const Map<String, String> pickupStatusLabels = {
    'pending': 'Pending',
    'scheduled': 'Scheduled',
    'picked_up': 'Picked Up',
    'cancelled': 'Cancelled',
  };
  
  static const Map<String, String> deliveryStatusLabels = {
    'pending': 'Pending',
    'in_transit': 'In Transit',
    'out_for_delivery': 'Out for Delivery',
    'delivered': 'Delivered',
    'failed': 'Failed',
  };
  
  static const Map<String, String> tripStatusLabels = {
    'upcoming': 'Upcoming',
    'departed': 'Departed',
    'in_transit': 'In Transit',
    'arrived': 'Arrived',
    'completed': 'Completed',
    'cancelled': 'Cancelled',
  };
  
  static const Map<String, String> itemCategories = {
    'documents': 'Documents',
    'clothing': 'Clothing',
    'electronics': 'Electronics',
    'food': 'Food',
    'furniture': 'Furniture',
    'appliance': 'Appliance',
    'others': 'Others',
  };
}

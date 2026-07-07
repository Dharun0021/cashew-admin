import 'package:flutter/material.dart';

class AppConstants {
  // UI Layout spacing
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  
  // Animation durations
  static const Duration durationShort = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 350);
  static const Duration durationLong = Duration(milliseconds: 500);

  // Screen breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1100.0;

  // App Meta
  static const String appName = 'Cashew Admin';
  static const String appVersion = '1.0.0';



  // Mock Customers data
  static final List<Map<String, dynamic>> mockCustomers = [
    {
      'id': 'c1',
      'name': 'Jane Cooper',
      'email': 'jane.cooper@example.com',
      'phone': '+1 (555) 019-2834',
      'totalOrders': 5,
      'totalSpend': 245.50,
      'status': 'Active',
      'avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
      'joinDate': '2025-11-12'
    },
    {
      'id': 'c2',
      'name': 'Wade Warren',
      'email': 'wade.warren@example.com',
      'phone': '+1 (555) 014-9382',
      'totalOrders': 2,
      'totalSpend': 43.96,
      'status': 'Active',
      'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      'joinDate': '2026-02-18'
    },
    {
      'id': 'c3',
      'name': 'Albert Flores',
      'email': 'albert.f@example.com',
      'phone': '+1 (555) 018-3829',
      'totalOrders': 8,
      'totalSpend': 412.30,
      'status': 'Active',
      'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      'joinDate': '2025-08-05'
    },
    {
      'id': 'c4',
      'name': 'Bessie Cooper',
      'email': 'bessie.c@example.com',
      'phone': '+1 (555) 011-8930',
      'totalOrders': 12,
      'totalSpend': 849.50,
      'status': 'Active',
      'avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      'joinDate': '2025-01-20'
    },
    {
      'id': 'c5',
      'name': 'Kristin Watson',
      'email': 'kristin.w@example.com',
      'phone': '+1 (555) 017-4829',
      'totalOrders': 1,
      'totalSpend': 18.98,
      'status': 'Inactive',
      'avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=150',
      'joinDate': '2026-04-10'
    }
  ];

  // Mock Notification Logs data
  static final List<Map<String, dynamic>> mockNotifications = [
    {
      'id': 'n1',
      'title': 'Weekend Cashew Sale!',
      'body': 'Get 15% off all flavored cashew products this weekend with code CASHEW15.',
      'type': 'Push Notification',
      'targetGroup': 'All Customers',
      'sentDate': '2026-05-18T10:00:00Z',
      'status': 'Sent'
    },
    {
      'id': 'n2',
      'title': 'Order Shipment Notification Template',
      'body': 'Hi {{name}}, your order {{order_id}} has been shipped! Track it here: {{tracking_url}}',
      'type': 'WhatsApp Placeholder UI',
      'targetGroup': 'Shipped Orders',
      'sentDate': '2026-05-15T12:30:00Z',
      'status': 'Template Active'
    },
    {
      'id': 'n3',
      'title': 'Cashew Butter Stock Back!',
      'body': 'Good news! Our popular Creamy Cashew Butter is back in stock. Order now before it runs out!',
      'type': 'Broadcast Notification',
      'targetGroup': 'Butter Lovers Group',
      'sentDate': '2026-05-10T14:15:00Z',
      'status': 'Sent'
    }
  ];
}
